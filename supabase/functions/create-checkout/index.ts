// =====================================================
// 2YN Specter - Edge Function: create-checkout
//
// The app sends { order_id }. We:
//   1. check the logged-in user owns this unpaid card order
//   2. read the items and prices FROM THE DATABASE (never from the phone)
//   3. ask Stripe to create a Checkout Session (hosted payment page)
//   4. save the session id on the order and return the page URL
//
// The Stripe secret key is read from Supabase secrets (STRIPE_SECRET_KEY).
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by Supabase
// automatically.
//
// Deploy with "Verify JWT" OFF: this code checks the login itself
// (step 1), which also works with the new sb_publishable_ keys.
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

// Small helper to call the Stripe API (form-encoded, like Stripe expects).
async function stripe(method: string, path: string, params?: URLSearchParams) {
  const response = await fetch(`https://api.stripe.com/v1/${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${Deno.env.get("STRIPE_SECRET_KEY")}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: params?.toString(),
  });
  const data = await response.json();
  if (!response.ok) throw new Error(data.error?.message ?? "Stripe error");
  return data;
}

Deno.serve(async (req) => {
  // The browser (web app) asks "may I call you?" first.
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;

    // Admin client: bypasses RLS, so only this server code may use it.
    const admin = createClient(supabaseUrl, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

    // 1. Who is calling? The app sends the user's login token.
    const token = (req.headers.get("Authorization") ?? "").replace("Bearer ", "");
    const { data: { user } } = await admin.auth.getUser(token);
    if (!user) return reply({ error: "Please log in again." }, 401);

    const { order_id } = await req.json();
    const { data: order } = await admin
      .from("orders")
      .select("*, order_items(*)")
      .eq("id", order_id)
      .single();

    if (!order || order.user_id !== user.id) return reply({ error: "Order not found." }, 404);
    if (order.payment_method !== "card") return reply({ error: "This order is Cash on Delivery." }, 400);
    if (order.payment_status === "paid") return reply({ paid: true });
    if (order.order_status === "cancelled") return reply({ error: "This order was cancelled." }, 400);

    // 2. Already have a payment page for this order? Re-use it if still open,
    //    so a customer who already paid is never charged twice.
    if (order.stripe_session_id) {
      const old = await stripe("GET", `checkout/sessions/${order.stripe_session_id}`);
      if (old.payment_status === "paid") {
        await admin.from("orders")
          .update({ payment_status: "paid", order_status: "processing" })
          .eq("id", order.id);
        return reply({ paid: true });
      }
      if (old.status === "open") return reply({ url: old.url });
    }

    // 3. Build the Stripe page from the database prices. Stripe wants cents.
    const doneUrl = `${supabaseUrl}/functions/v1/payment-done`;
    const params = new URLSearchParams({
      mode: "payment",
      success_url: `${doneUrl}?result=success`,
      cancel_url: `${doneUrl}?result=cancel`,
      client_reference_id: order.order_code,
      "metadata[order_id]": String(order.id),
    });
    if (user.email) params.append("customer_email", user.email);

    order.order_items.forEach((item: any, i: number) => {
      params.append(`line_items[${i}][quantity]`, String(item.qty));
      params.append(`line_items[${i}][price_data][currency]`, "usd");
      params.append(`line_items[${i}][price_data][unit_amount]`, String(Math.round(Number(item.unit_price) * 100)));
      params.append(`line_items[${i}][price_data][product_data][name]`, item.product_name);
    });

    const session = await stripe("POST", "checkout/sessions", params);

    // 4. Remember the session, so verify-payment can check it later.
    await admin.from("orders").update({ stripe_session_id: session.id }).eq("id", order.id);

    return reply({ url: session.url });
  } catch (e) {
    console.error(e);
    return reply({ error: String((e as Error).message ?? e) }, 500);
  }
});
