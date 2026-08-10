<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('pickup_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('request_id')->constrained('pickup_requests')->cascadeOnDelete();
            $table->foreignId('category_id')->constrained('waste_categories')->cascadeOnDelete();
            $table->decimal('berat_estimasi', 8, 2);
            $table->decimal('berat_aktual', 8, 2)->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('pickup_items');
    }
};
