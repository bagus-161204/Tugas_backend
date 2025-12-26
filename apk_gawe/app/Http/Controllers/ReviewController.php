<?php
namespace App\Http\Controllers;

use App\Models\Review;
use App\Models\Job;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Http\Resources\ReviewResource;
use App\Http\Resources\ReviewCollection;
use App\Http\Requests\StoreReviewRequest;

class ReviewController extends Controller
{
    public function index($jobId)
    {
        $job = Job::findOrFail($jobId);
        $reviews = $job->reviews()->with('user')->get();
        return new ReviewCollection($reviews);
    }

    public function store(StoreReviewRequest $request, $jobId)
    {
        $job = Job::findOrFail($jobId);

        $review = new Review();
        $review->comment = $request->comment;
        $review->job_id = $job->id;
        $review->user_id = $request->user()->id;
        $review->save();

        return (new ReviewResource($review->load('user')))->response()->setStatusCode(201);
    }

    public function destroy(Request $request, $id)
    {
        $review = Review::findOrFail($id);
        if ($review->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }
        $review->delete();
        return response()->json(null, 204);
    }
}
