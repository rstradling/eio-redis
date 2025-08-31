open OUnit2
open Redis_ocaml 
open Eio.Std
  open Client.ResponseReader

let test_connect_client _ = 
  Eio_main.run @@ fun env ->
    Switch.run ~name:"test" @@ fun sw ->
    let net = Eio.Stdenv.net env in
    let addr = `Tcp (Eio.Net.Ipaddr.V4.loopback, 6379) in
    let flow = Client.connect_client ~sw:sw ~net:net ~addr:addr in
    let ping_res = Client.ping flow in 
    let ping_exp = SimpleString("PONG") in
    assert_equal ~msg:"Client should receive PONG" ping_exp ping_res;
    let set_res = Client.set flow "mykey" "myvalue" in
    let set_exp = SimpleString("OK") in
    assert_equal ~msg:"Client should recieve OK" set_exp set_res;
    traceln "Test: completed commands" 

let suite =
  "Client Tests" >::: [
    "Test connect_client" >:: test_connect_client
  ]
let () =
  run_test_tt_main suite
