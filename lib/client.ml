open Eio.Std
open Eio.Net

let connect_client ~net ~addr =
    Switch.run ~name:"client" @@ fun sw ->
    traceln "Client: connecting to server";
    let flow = connect ~sw net addr in
    let text = Eio.Flow.read_all flow;
    traceln "Client: received %S" text; 
    text
