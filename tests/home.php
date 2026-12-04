<?php

$_SERVER["REQUEST_URI"] = "/";

ob_start();

include __DIR__ . "/../app/index.php";

$output = ob_get_clean();

if (strpos($output, "Hello from cloud") == false) {

    echo "FAIL: The home page did not say hello\n";

    exit(1);
}

echo "PASS: Home page is working correctly\n";

