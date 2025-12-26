use App\Models\Job;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Http\Resources\JobResource;
use App\Http\Resources\JobCollection;
use App\Http\Requests\StoreJobRequest;
use App\Http\Requests\UpdateJobRequest;

class JobController extends Controller
{
    public function index()
    {
        $jobs = Job::with('user')->paginate(10);
        return new JobCollection($jobs);
    }

    public function show($id)
    {
        $job = Job::with(['user', 'reviews.user'])->findOrFail($id);
        return new JobResource($job);
    }

    public function store(StoreJobRequest $request)
    {
        $data = $request->only(['title', 'description']);
        $data['user_id'] = $request->user()->id;

        $job = Job::create($data);

        return (new JobResource($job))->response()->setStatusCode(201);
    }

    public function update(UpdateJobRequest $request, $id)
    {
        $job = Job::findOrFail($id);

        $this->authorize('update', $job);

        $job->update($request->only(['title', 'description']));
        return new JobResource($job);
    }

    public function destroy($id)
    {
        $job = Job::findOrFail($id);
        $this->authorize('delete', $job);
        $job->delete();
        return response()->json(null, 204);
    }
}
        return response()->json(null, 204);
    }
}
