<?php
namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateJobRequest extends FormRequest
{
    public function authorize(): bool
    {
        return auth()->check();
    }

    public function rules(): array
    {
        return [
            'title' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|required|string|min:10',
        ];
    }

    public function messages(): array
    {
        return [
            'title.required' => 'Title wajib diisi.',
            'description.required' => 'Description wajib diisi.',
        ];
    }
}
