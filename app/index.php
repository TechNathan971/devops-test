<?php

$env = getenv("APP_ENV");

if ($env == false) {
    $env = "local";
}
if ($_SERVER["REQUEST_URI"] == "/health") {
    echo "ok";
    exit();
}
echo "<h1>Hello from cloud run</h1>";
echo "<p>env: " . $env . "</p>";
echo "<p>php version: " . phpversion() . "</p>";