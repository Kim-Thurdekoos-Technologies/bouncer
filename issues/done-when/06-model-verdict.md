# Judge the original promise and keep grading private

## Outcome

The private job builds the request by code and returns a decision for each item.

## Done when

- The model receives the approved sentence, named test source, run results, raw output and control evidence.
  `verdict::builds_request_from_record`
- A calibration or provider failure produces a recorded could-not-judge outcome.
  `verdict::records_unavailability`
- Builder-visible results expose only item identity, status, test names and attempt count.
  `verdict::limits_public_output`
- Paid calls stay within the approved allowance across concurrent requests and calibration.
  `verdict::enforces_approved_budget`

## Not in this slice

- Implementing in Bouncer. This slice belongs in bouncer-judge. Use a stand-in until Mia approves the provider, spending and sending private evidence.

## Read first

- docs/done-when-contract.md
- docs/adr/0003-token-reads-runs.md
