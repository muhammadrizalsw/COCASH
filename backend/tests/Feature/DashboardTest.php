<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use RefreshDatabase;

    public function test_dashboard_returns_summary_when_financial_tables_are_empty(): void
    {
        Sanctum::actingAs(User::factory()->create(['peran' => 'pengguna']));

        $this->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('ringkasan.total_saldo', 0)
            ->assertJsonPath('ringkasan.pemasukan_bulan_ini', 0)
            ->assertJsonPath('ringkasan.pengeluaran_bulan_ini', 0)
            ->assertJsonPath('detail_peran.tagihan_saya', null);
    }

    public function test_dashboard_includes_existing_cash_transactions_in_its_summary(): void
    {
        $user = User::factory()->create(['peran' => 'pengguna']);
        Sanctum::actingAs($user);

        DB::table('kas_masuk')->insert([
            'tanggal' => now()->toDateString(),
            'nominal' => 500,
            'sumber' => 'Iuran',
            'keterangan' => 'Pembayaran iuran',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
        DB::table('kas_keluar')->insert([
            'id_pencatat' => $user->id_pengguna,
            'tanggal' => now()->toDateString(),
            'nominal' => 100,
            'keterangan' => 'Alat tulis',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $this->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('ringkasan.total_saldo', 400)
            ->assertJsonPath('ringkasan.pemasukan_bulan_ini', 500)
            ->assertJsonPath('ringkasan.pengeluaran_bulan_ini', 100);
    }
}
