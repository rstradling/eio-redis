open Eio.Std
open Eio.Net


module ResponseReader = struct
  type resp =
    | SimpleString of string
    | Error of string
    | Integer of int
    | BulkString of string option
    | Array of resp list

  exception Parse_error of string
  let rec parse_resp : resp Eio.Buf_read.parser = fun reader ->
    let first_char = Eio.Buf_read.take 1 reader in
    match first_char with
    | "+" ->
        SimpleString (Eio.Buf_read.line reader)
    | "-" ->
        Error (Eio.Buf_read.line reader)
    | ":" ->
      (* Integer: read until \r\n *)
        let s = Eio.Buf_read.line reader in
        (match int_of_string_opt s with 
         | Some i -> Integer i
         | None -> raise (Parse_error "Invalid integer"))
    | "$" ->
      (* Bulk string: read length, then data *)
      let len_str = Eio.Buf_read.line reader in
      (match int_of_string_opt len_str with
       | Some len ->
            if len = -1 then
              BulkString None
            else
              let data = Eio.Buf_read.take len reader in
              let terminator = Eio.Buf_read.take 2 reader in
              if terminator = "\r\n" then
                BulkString (Some data)
              else
                raise (Parse_error "Invalid bulk string terminator")
       | None -> raise (Parse_error "Invalid bulk string length"))
    | "*" ->
      let num_elements_str = Eio.Buf_read.line reader in
      (match int_of_string_opt num_elements_str with
       | Some n ->
          let rec parse_elements n acc =
            if n = 0 then List.rev acc
            else
              let element = parse_resp reader in
              parse_elements (n - 1) (element :: acc)
          in
          Array (parse_elements n[])
       | None -> raise (Parse_error "Invalid array length"))
    | c -> raise (Parse_error ("Invalid RESP type: " ^c))
end

module Client = struct
  let id flow =
    traceln "Client: sending ID";
    Eio.Flow.write flow [Cstruct.of_string "*1\r\n$2\r\nID\r\n"];
    let reader = Eio.Buf_read.of_flow flow ~max_size:1024 in
    ResponseReader.parse_resp reader
end


let connect_client ~sw ~net ~addr =
  let flow = connect ~sw net addr in
  traceln "Client: connected";
  flow

let ping flow =
    traceln "Client: sending PING";
    Eio.Flow.write flow [Cstruct.of_string "*1\r\n$4\r\nPING\r\n"];
    let reader = Eio.Buf_read.of_flow flow ~max_size:1024 in
    ResponseReader.parse_resp reader

let set flow key value =
    traceln "Client: sending SET %s %s" key value;
    let cmd = Printf.sprintf "*3\r\n$3\r\nSET\r\n$%d\r\n%s\r\n$%d\r\n%s\r\n"
              (String.length key) key (String.length value) value in
    Eio.Flow.write flow [(Cstruct.of_string cmd)];
    let reader = Eio.Buf_read.of_flow flow ~max_size:1024 in
    ResponseReader.parse_resp reader
