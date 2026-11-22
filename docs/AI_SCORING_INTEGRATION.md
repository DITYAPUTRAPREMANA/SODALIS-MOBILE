# Flutter Integration with the AI Scoring Model

This guide describes a direct Flutter request to the existing model endpoint
`POST /predict` through its ngrok URL.

> **Security and privacy warning:** `/predict` returns `Credit Score` and
> `Keterangan`. Any app that calls it receives that response, regardless of
> whether its UI displays the values. If a borrower submits the request from
> their device, the borrower can inspect the response. This direct integration
> therefore does **not** enforce the requirement that AI scores are visible
> only to investors. Use dummy data during development. For production score
> isolation, a trusted backend must call `/predict` and return role-specific
> responses.

## 1. Confirm the Model Contract and Input Meanings

The model expects the following JSON field names and types:

| Field | Type | Accepted values / meaning |
|---|---|---|
| `Home_Ownership` | `string` | `rent`, `mortgage`, `own` |
| `Loan_Purpose` | `string` | `education`, `medical`, `venture`, `personal` |
| `Payment_History` | `integer` | Number of payments per month, per current app input; verify with the model owner |
| `Previous_Loan` | `string` | `yes` or `no` |
| `Parental_Income_IDR_Monthly` | `number` | Monthly parental income in IDR |
| `Loan_Amount_IDR` | `integer` | Requested amount in IDR |
| `Working_Student` | `string` | `bekerja_karena_butuh` or `bekerja_optional` |
| `Course_Credits` | `integer` | Number of SKS |
| `Liability` | `integer` | Number of dependents/liabilities as defined by the model |
| `Attendance` | `number` | Attendance percentage |
| `Grade_Average` | `number` | GPA |
| `Parent_Job` | `string` | A category supported by the model encoder |
| `Residence_Type` | `string` | `urban` or `rural` |

The current form sends `Payment_History` as the number of payments per month,
separate from the application's `payment_history_months` field. Confirm that
this interpretation and unit match the model implementation before using real
applications.

The form now uses the model's categorical values for home ownership, residence,
working-student type, and loan purpose. `Parent_Job` is passed through from the
existing dropdown because its accepted encoder categories have not yet been
confirmed. Check those exact values with the model owner; unsupported values
should result in a visible API error rather than a guessed mapping.

## 2. Add Flutter Request and Response Models

Keep the model request separate from the borrower-facing loan/status model.
The request model should serialize exactly the 13 field names above.

The model response is:

```json
{
  "Status Kelayakan": "Layak",
  "Credit Score": 712.45,
  "Keterangan": "Penjelasan hasil penilaian"
}
```

Parse these three keys explicitly. Treat `Credit Score` as a number (`num`) and
convert it to a Dart `double`; do not assume the server always encodes it as an
integer. Validate the status and score range before using the response.

Do not fabricate `risk_tier`, `ai_trust_score`, or `score_tier`: those fields
are not returned by the documented model endpoint.

## 3. Update the Application Form

Update
[`apply_loan_screen.dart`](../lib/features/borrower/screens/apply_loan_screen.dart).
The form builds a separate `AiScoringRequest`, calls the model, and then sends
the application through the existing `BorrowerService`.

### Form changes

1. Keep the loan application's fields separate from `AiScoringRequest`. The
   model's JSON names are not the same as the existing database/API names.
2. Collect or load all model inputs. The form now has a separate
   `Payment_History` input for payments per month and retains the existing
   payment-history-in-months input for the application API.
3. Use the model's categories for the AI request. The borrower API still
   receives a boolean `working_student`, so the selected model category is not
   persisted distinctly in that existing application field.
4. Validate required values, numeric ranges, and categories before making the
   model request. The current demo defaults for personal and financial values
   have been removed.

Loan-purpose display choices are mapped to the model's broad purpose
categories. Home-ownership and residence fields use the model's exact values.
The parent-job dropdown is still passed through unchanged; its exact accepted
values have not been confirmed with the model owner.

The app calls `/predict` before `BorrowerService.submitLoanApplication`.
`/predict` returns a result but does not create a loan; Flutter then inserts the
loan directly into Supabase. The response's `Credit Score` is rounded and
stored in `loans.ai_score`. The status and explanation are not persisted.

## 4. Call the ngrok `POST /predict` Endpoint

The app uses `AI_SCORING_BASE_URL` for the ngrok origin, without `/predict`:

```text
https://your-tunnel.ngrok-free.app
```

The configuration is declared in `supabase_config.dart`:

```dart
static const aiScoringBaseUrl =
    String.fromEnvironment('AI_SCORING_BASE_URL');
```

`AiScoringService` uses its own Dio client and does not send a Supabase JWT to
the model. A typical request is:

```dart
final response = await _dio.post<Map<String, dynamic>>(
  '/predict',
  data: request.toJson(),
);
```

Configure `_dio` with `baseUrl: aiScoringBaseUrl`, JSON headers, and reasonable
connect/receive timeouts. If ngrok returns its browser-warning page to the
client, the `ngrok-skip-browser-warning` header may bypass that page; it is not
authentication or access control.

Parse the response with the response model from Step 2. Report network,
non-success HTTP, empty-response, and invalid-response errors visibly. Do not
substitute a default score or approval result when the request fails.

Loan data is submitted and read directly through Supabase. There is no separate
application `API_BASE_URL`. Run the app with the Supabase and model
configuration:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY \
  --dart-define=AI_SCORING_BASE_URL=https://your-tunnel.ngrok-free.app
```

Keep both the model server and ngrok tunnel running. The tunnel URL may change
after a restart; update `AI_SCORING_BASE_URL` and restart the Flutter app.

The current submit flow calls `/predict`, then inserts the loan and rounded
`Credit Score` into `public.loans`. The score is not displayed in the borrower
UI, but direct client access and the current table policies do not provide
score confidentiality or score integrity.

## 5. Test the Request, Response, and Access Implications

Use synthetic data only. The request/response model tests are in
[`ai_scoring_model_test.dart`](../test/features/ai_scoring/models/ai_scoring_model_test.dart).
Before testing against the live model, confirm the model server and ngrok
tunnel are running, then verify:

1. The request goes to `POST https://<ngrok-host>/predict`.
2. The JSON contains all 13 case-sensitive field names from Step 1, with the
   expected types, units, and model-supported categories.
3. Invalid/missing fields, unsupported categories, timeouts, and non-success
   HTTP responses produce a visible error; none displays a fallback score.
4. Both integer and decimal JSON values for `Credit Score` are handled as a
   number, and `Status Kelayakan` and `Keterangan` are parsed from their exact
   response keys.
5. A successful `/predict` call is followed by a Supabase loan insert. Verify
   the loan row and its rounded `ai_score`; the model's eligibility status and
   explanation are not stored.
6. The complete response can be inspected by the device making the request,
   including `Credit Score` and `Keterangan`.

Test the model endpoint and Supabase persistence independently. Do not use real
borrower information while the model endpoint and current loan-table policies
lack appropriate authentication, role authorization, and score-integrity
controls.

## Production Limitation

Direct client access is suitable only when exposing the complete model response
to that client is acceptable. If borrowers must not see the score, do not call
`/predict` from the borrower app. Keep the same model endpoint, but call it
server-to-server from an authenticated backend that stores the response and
returns a borrower-safe status separately from investor-authorized assessment
details.
