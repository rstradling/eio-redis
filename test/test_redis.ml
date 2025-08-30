open OUnit2
open Redis_ocaml 
open Eio.Std

let test_connect_client _ = 
  Eio_main.run @@ fun env ->
  let _, con = Client.connect_client ~net:(Eio.Stdenv.net env) ~addr:(`Tcp (Eio.Net.Ipaddr.V4.loopback, 6379)) in
    traceln "Here I am";
    assert_equal "foo" "foo"
    let res = Client.ping con
    assert_equal "text" res;

let suite =
  "Client Tests" >::: [
    "Test connect_client" >:: test_connect_client
  ]
let () =
  run_test_tt_main suite
