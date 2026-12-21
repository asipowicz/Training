# Enable the AI Review button

The static GitHub Pages app cannot safely store an OpenAI API key. The AI review runs in a Supabase Edge Function that verifies the signed-in user, reads only that user's training data through RLS, and sends recent workout/check-in data to OpenAI.

1. Create an OpenAI API key at https://platform.openai.com/api-keys and enable API billing. ChatGPT Plus does not include API credits. Never paste the key into GitHub, the app, or chat.
2. In Supabase project `kpcbxsxychxaqqwditao`, open **Edge Functions** and create a function named exactly `ai-training-review`.
3. Paste the complete code from `supabase/functions/ai-training-review/index.ts` into the function editor and deploy it. If using Supabase CLI, deploy with `supabase functions deploy ai-training-review --no-verify-jwt`.
4. In Supabase **Edge Function Secrets**, add `OPENAI_API_KEY` with your OpenAI API key. The function uses Supabase-provided `SUPABASE_URL` and `SUPABASE_ANON_KEY` environment variables.
5. Disable the platform's **Verify JWT** option for this function if it rejects the new Supabase publishable key. The function still checks the signed-in user's access token via `auth.getUser` and RLS before accessing their training history.
6. Open My Training on iPhone, sign in under Settings → Cloud sync, go to Coach and press **Generate AI Review**.

**Privacy and cost:** Each button press sends up to 16 recent workouts and 28 check-ins (including notes) to OpenAI. OpenAI API usage incurs separate charges. The function does not send your email address, name, or user ID to OpenAI. Do not log sensitive personal information in training notes if you don't want it included in an AI review. No training program changes are applied automatically.

**Security:** The OpenAI key belongs only in Supabase Secrets. Rotate any previously exposed Supabase secret key. This is an initial implementation without server-side per-user request quotas; add rate limiting and spending limits before wider/public use.
