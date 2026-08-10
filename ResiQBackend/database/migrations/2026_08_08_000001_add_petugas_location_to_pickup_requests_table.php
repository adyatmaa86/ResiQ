<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('pickup_requests', function (Blueprint $table) {
            $table->decimal('petugas_latitude', 10, 8)->nullable()->after('longitude');
            $table->decimal('petugas_longitude', 11, 8)->nullable()->after('petugas_latitude');
            $table->timestamp('petugas_lokasi_diperbarui')->nullable()->after('petugas_longitude');
        });
    }

    public function down(): void
    {
        Schema::table('pickup_requests', function (Blueprint $table) {
            $table->dropColumn(['petugas_latitude', 'petugas_longitude', 'petugas_lokasi_diperbarui']);
        });
    }
};
