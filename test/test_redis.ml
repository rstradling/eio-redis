  open OUnit2

  let connection _ = assert_string "foo" (Client.connect_client "127.0.0.1" 6379)

  let () =
    run_test_tt_main
      ("client tests" >:::
        [
          "make connection" >:: connection;
        ])
