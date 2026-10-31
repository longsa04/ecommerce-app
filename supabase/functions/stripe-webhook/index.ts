// =====================================================
// 2YN Specter - Edge Function: stripe-webhook
//
// STRIPE calls this address by itself when a payment succeeds.
// So the order is marked Paid even if the customer closes the app
// before coming back from the Stripe page.
//
// It is a second safety net next to verify-payment: whichever runs
// first marks the order paid, the other one changes nothing.
//
// Secrets needed (Supabase > Edge Functions > Secrets):
//   STRIPE_WEBHOOK_SECRET  the "Signing secret" (whsec_...) from
//                          Stripe > Developers > Webhooks
//
// Deploy with "Verify JWT" OFF, because Stripe does not send a login token.
// Instead we check Stripe's signature: only a message signed with the
// webhook secret is accepted, so nobody can fake a "paid" message.
// =====================================================

import { createClient } from "npm:@supabase/supabase-js@2";

// "a1b2..." -> bytes
function hexToBytes(hex: string) {
  const bytes = new Uint8Array(hex.length / 2);
  for (let i = 0; i < bytes.length; i++) {
    bytes[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  }
  return bytes;
}

// Check the Stripe-Signature header: "t=1700000000,v1=abc...,v1=def..."
// Stripe signs "<t>.<body>" with HMAC-SHA256 and the webhook secret.
async function isFromStripe(body: string, header: string, secret: string) {
  let timestamp = "";
  const signatures: string[] = [];
  for (const part of header.split(",")) {
    const [key, value] = part.split("=");
    if (key === "t") timestamp = value;
    if (key === "v1") signatures.push(value);
  }
  if (!timestamp || signatures.length === 0) return false;

  // Refuse old messages (older than 5 minutes), so they cannot be replayed.
  if (Math.abs(Date.now() / 1000 - Number(timestamp)) > 300) return false;

  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["verify"],
  );
  for (const signature of signatures) {
    // crypto.subtle.verify compares safely (constant time)
    const ok = await crypto.subtle.verify(
      "HMAC", key, hexToBytes(signature), encoder.encode(`${timestamp}.${body}`),
    );
    if (ok) return true;
  }
  return false;
}

Deno.serve(async (req) => {
  // Read the body as plain text: the signature is made from the exact text.
  const body = await req.text();
  const header = req.headers.get("Stripe-Signature") ?? "";
  const secret = Deno.env.get("STRIPE_WEBHOOK_SECRET") ?? "";

  if (!secret || !(await isFromStripe(body, header, secret))) {
    return new Response("Invalid signature", { status: 400 });
  }

  try {
    const event = JSON.parse(body);

    // Card payments are paid right away ("completed").
    // Some other methods confirm later ("async_payment_succeeded").
    const paidEvents = ["checkout.session.completed", "checkout.session.async_payment_succeeded"];
    const session = event.data?.object;

    if (paidEvents.includes(event.type) && session?.payment_status === "paid") {
      // create-checkout saved our order id in the session metadata
      const orderId = session.metadata?.order_id;
      const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

      const { data: order } = await admin
        .from("orders")
        .select("id, payment_status, order_status")
        .eq("id", orderId)
        .single();

      if (order && order.payment_status !== "paid") {
        // Only move a new order forward. Never undo what the admin set.
        const changes: Record<string, string> = { payment_status: "paid" };
        if (order.order_status === "pending") changes.order_status = "processing";
        await admin.from("orders").update(changes).eq("id", order.id);
      }
    }

    // Always answer 200 to a real Stripe message, otherwise Stripe retries it.
    return new Response(JSON.stringify({ received: true }), {
      headers: { "Content-Type": "application/json" },
    });
  } catch (e) {
    console.error(e);
    return new Response("Webhook error", { status: 500 });
  }
});
