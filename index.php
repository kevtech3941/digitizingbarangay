<?php

require_once __DIR__ . '/app/Helpers/functions.php';

// Use the app's configured timezone (Asia/Manila by default) instead of php.ini's,
// so dates PHP shows and stores match the barangay's local day.
$appConfig = require __DIR__ . '/config/app.php';
date_default_timezone_set($appConfig['timezone'] ?: 'Asia/Manila');

// Central error handling: every error and uncaught exception is logged to
// storage/logs/app_errors.log with a reference code and shown as a friendly page
// (details only when APP_DEBUG=true). See app/Core/ErrorHandler.php.
\App\Core\ErrorHandler::register((bool)$appConfig['debug'], __DIR__ . '/storage/logs');

require_once __DIR__ . '/routes/web.php';

use App\Helpers\Auth;
Auth::start();

// Attempt auto-login from remember-me cookie
if (!Auth::check()) {
    Auth::attemptAutoLogin();
}

// Once-a-day deadline check (due soon / overdue notifications), triggered by the first
// signed-in request of the day. Failures are logged and never block the page.
if (Auth::check()) {
    try {
        \App\Helpers\DeadlineMonitor::runDaily();
    } catch (\Throwable $e) {
        \App\Core\ErrorHandler::report($e, 'DeadlineMonitor::runDaily');
    }
}

$method = $_SERVER['REQUEST_METHOD'];
$uri = $_SERVER['REQUEST_URI'];

$router->dispatch($method, $uri);
