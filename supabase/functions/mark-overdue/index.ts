import { jsonResponse } from '../_shared/cors.ts';
import { createServiceClient } from '../_shared/supabase.ts';

Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  const cronSecret = Deno.env.get('CRON_SECRET') ?? '';
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  const auth = req.headers.get('Authorization') ?? '';
  const headerSecret = req.headers.get('x-cron-secret') ?? '';

  const authorized = (cronSecret && headerSecret === cronSecret) ||
    (serviceKey && auth === `Bearer ${serviceKey}`);

  if (!authorized) {
    return jsonResponse({ error: 'Unauthorized' }, 401);
  }

  try {
    const service = createServiceClient();
    const { data, error } = await service.rpc('mark_overdue_installments');
    if (error) {
      return jsonResponse({ error: error.message }, 500);
    }
    return jsonResponse({ updated_count: data ?? 0 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Cron error';
    return jsonResponse({ error: message }, 500);
  }
});
