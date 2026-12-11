<?php

namespace App\Providers;

use App\Services\Cart;
use Illuminate\Pagination\Paginator;
use Illuminate\Support\Facades\View;
use Illuminate\Validation\Rules\Password;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Facades\URL;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        // Force HTTPS in production (Render).
        if ($this->app->environment('production')) {
            URL::forceScheme('https');
        }

        // Custom pagination.
        Paginator::defaultView('partials.pagination');

        // Password policy.
        Password::defaults(function () {
            $rule = Password::min(config('shop.password_min_length'))
                ->letters()->mixedCase()->numbers()->symbols();

            return config('shop.password_leak_check') && ! app()->runningUnitTests()
                ? $rule->uncompromised()
                : $rule;
        });

        // Cart count in the header.
        View::composer('layouts.app', function ($view) {
            $view->with('cartCount', app(Cart::class)->count());
        });
    }
}
