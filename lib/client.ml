open Eio.Std
open Eio.Net

let connect_client ~net ~addr =
    Switch.run ~name:"client" @@ fun sw ->
    traceln "Client: connecting to server";
    (sw, connect ~sw net addr)

let ping flow =
    traceln "Client: sending PING";
    Eio.Flow.write flow [Cstruct.of_string "*1\r\n$4\r\nPING\r\n"];
    let buf = Cstruct.create 1024 in
    let bytes_read = Eio.Flow.single_read flow buf in
    let text = Cstruct.to_string ~len:bytes_read buf in
    traceln "Client: received %d bytes: %S" bytes_read text;
    text
    
