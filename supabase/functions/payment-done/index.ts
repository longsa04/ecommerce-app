// =====================================================
// 2YN Specter - Edge Function: payment-done
//
// Stripe sends the customer here after paying (or pressing Back/Cancel).
// It only shows a short message. The app itself checks the payment
// (verify-payment) when the customer returns to it.
//
// Deploy with "Verify JWT" OFF, because Stripe's redirect does not
// carry a login token. It reads nothing and changes nothing, so this is safe.
// =====================================================

Deno.serve((req) => {
  const result = new URL(req.url).searchParams.get("result");

  const message = result === "success"
    ? "Payment received - thank you!\n\nPlease close this page and go back to the 2YN Specter app."
    : "Payment was not completed.\n\nPlease close this page and go back to the 2YN Specter app.";

  return new Response(message, {
    headers: { "Content-Type": "text/plain; charset=utf-8" },
  });
});
