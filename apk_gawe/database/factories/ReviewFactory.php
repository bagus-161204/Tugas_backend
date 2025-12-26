<?php
namespace Database\Factories;

use App\Models\Review;
use App\Models\Job;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class ReviewFactory extends Factory
{
    protected $model = Review::class;

    public function definition()
    {
        return [
            'comment' => $this->faker->sentence(),
            'job_id' => Job::factory(),
            'user_id' => User::factory(),
        ];
    }
}
