<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthLoginTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_returns_the_authenticated_users_role(): void
    {
        foreach (['admin', 'pengguna'] as $role) {
            $user = User::factory()->create(['peran' => $role]);

            $this->postJson('/api/login', [
                'nim' => $user->nim,
                'password' => 'password',
            ])
                ->assertOk()
                ->assertJsonPath('user.peran', $role);
        }
    }
}
