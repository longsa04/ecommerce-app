// =====================================================
// 2YN Specter - Edge Function: verify-payment
//
// The app sends { order_id } after the customer comes back from Stripe.
// We ask STRIPE (not the phone) whether the order is paid.
// If yes: payment_status = paid, order_status = processing.
//
// Only this function (with the service role key) can mark an order paid,
// so a customer cannot fake a payment from the app.
//
// Deploy with "Verify JWT" OFF: this code checks the login itself.
// =====================================================

import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function reply(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

    const admin = createClient(supabaseUrl, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

    // Who is calling? The app sends the user's login token.
    const token = (req.headers.get("Authorization") ?? "").replace("Bearer ", "");
    const { data: { user } } = await admin.auth.getUser(token);
    if (!user) return reply({ error: "Please log in again." }, 401);

    const { order_id } = await req.json();
    const { data: order } = await admin
      .from("orders")
      .select("id, user_id, payment_status, order_status, stripe_session_id")
      .eq("id", order_id)
      .single();

    if (!order || order.user_id !== user.id) return reply({ error: "Order not found." }, 404);
    if (order.payment_status === "paid") return reply({ payment_status: "paid" });
    if (!order.stripe_session_id) return reply({ payment_status: order.payment_status });

    // Ask Stripe about this payment page.
    const response = await fetch(
      `https://api.stripe.com/v1/checkout/sessions/${order.stripe_session_id}`,
      { headers: { Authorization: `Bearer ${Deno.env.get("STRIPE_SECRET_KEY")}` } },
    );
    const session = await response.json();
    if (!response.ok) throw new Error(session.error?.message ?? "Stripe error");

    if (session.payment_status === "paid") {
      // Only move a new order forward. Never undo what the admin set.
      const changes: Record<string, string> = { payment_status: "paid" };
      if (order.order_status === "pending") changes.order_status = "processing";
      await admin.from("orders").update(changes).eq("id", order.id);
      return reply({ payment_status: "paid" });
    }

    // Not paid (yet). A declined card or Cancel keeps the order unpaid,
    // so the customer can try again from My Orders.
    return reply({ payment_status: "unpaid" });
  } catch (e) {
    console.error(e);
    return reply({ error: String((e as Error).message ?? e) }, 500);
  }
});
