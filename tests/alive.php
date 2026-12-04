<?php

$_SERVER["REQUEST_URI"] = "/health";

register_shutdown_function(function () {

    $output = ob_get_clean();

    if ($output == false || $output != "ok") {

        echo "FAIL: health gave '$output' instead of ok\n";

        exit(1);
    }
    echo "PASS: health is ok\n";
});
ob_start();

include __DIR__ . "/../app/index.php";