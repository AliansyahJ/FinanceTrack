<?php
/**
 * FinanceTrack — Database Connection Configuration
 * Menggunakan PDO dengan Prepared Statements & Exception Mode
 */

/**
 * Muat variabel lingkungan dari file .env di root proyek (jika ada).
 * Berguna untuk deployment hosting tanpa perlu mengubah file kode ini.
 */
(static function (): void {
    $envPath = __DIR__ . '/../.env';
    if (!is_file($envPath) || !is_readable($envPath)) {
        return;
    }
    $lines = file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if ($lines === false) {
        return;
    }
    $canPutenv = function_exists('putenv');
    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || $trimmed[0] === '#' || strpos($trimmed, '=') === false) {
            continue;
        }
        [$key, $val] = explode('=', $trimmed, 2);
        $key = trim($key);
        $val = trim($val);
        if (strlen($val) >= 2 && (($val[0] === '"' && substr($val, -1) === '"') || ($val[0] === "'" && substr($val, -1) === "'"))) {
            $val = substr($val, 1, -1);
        }
        if ($key !== '' && !isset($_ENV[$key]) && !isset($_SERVER[$key]) && getenv($key) === false) {
            $_ENV[$key] = $val;
            $_SERVER[$key] = $val;
            if ($canPutenv) {
                @putenv("{$key}={$val}");
            }
        }
    }
})();

$ftEnv = static function (string $key, string $default): string {
    if (isset($_ENV[$key]) && $_ENV[$key] !== '') {
        return (string)$_ENV[$key];
    }
    if (isset($_SERVER[$key]) && $_SERVER[$key] !== '') {
        return (string)$_SERVER[$key];
    }
    $val = getenv($key);
    if ($val !== false && $val !== '') {
        return (string)$val;
    }
    return $default;
};

// Zona waktu default aplikasi (WIB / Asia/Jakarta) agar konsisten di server hosting
if (function_exists('date_default_timezone_set')) {
    date_default_timezone_set($ftEnv('APP_TIMEZONE', 'Asia/Jakarta'));
}

// Konfigurasi Database (.env / environment variable, fallback default XAMPP)
define('DB_HOST', $ftEnv('DB_HOST', '127.0.0.1'));
define('DB_PORT', $ftEnv('DB_PORT', '3306'));
define('DB_NAME', $ftEnv('DB_NAME', 'financetrack_db'));
define('DB_USER', $ftEnv('DB_USER', 'root'));
define('DB_PASS', $_ENV['DB_PASS'] ?? $_SERVER['DB_PASS'] ?? (getenv('DB_PASS') !== false ? (string)getenv('DB_PASS') : ''));

/**
 * Mendapatkan koneksi PDO ke database MySQL
 * @return PDO
 * @throws PDOException
 */
function getDbConnection(): PDO {
    static $pdo = null;

    if ($pdo === null) {
        $dsn = sprintf('mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME);
        $options = [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
            PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci"
        ];

        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, $options);
        } catch (PDOException $e) {
            // Log pesan error teknis ke error_log, jangan tampilkan password ke browser
            error_log('Database Connection Error: ' . $e->getMessage());
            throw $e;
        }
    }

    return $pdo;
}

/**
 * Helper untuk memeriksa apakah database sudah terhubung
 * @return bool
 */
function isDbConnected(): bool {
    try {
        getDbConnection();
        return true;
    } catch (\Throwable $e) {
        return false;
    }
}

