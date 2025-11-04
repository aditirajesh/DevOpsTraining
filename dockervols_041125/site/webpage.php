<?php
// Read secrets either from env vars (pointing to files) or default swarm-style paths
$userFile = getenv('DB_USER_FILE') ?: '/run/secrets/db_user';
$passFile = getenv('DB_PASS_FILE') ?: '/run/secrets/db_password';

$dbUser = trim(file_get_contents($userFile));
$dbPass = trim(file_get_contents($passFile));

// Other connection params
$host = getenv('DB_HOST') ?: 'db';
$dbname = getenv('DB_NAME') ?: 'appdb';
$dsn = "mysql:host=$host;port=3306;dbname=$dbname;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $dbUser, $dbPass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
    ]);
    echo "<h1>✅ DB connection successful!</h1>";
} catch (PDOException $e) {
    echo "<h1>❌ DB connection failed:</h1><pre>" . htmlspecialchars($e->getMessage()) . "</pre>";
}
