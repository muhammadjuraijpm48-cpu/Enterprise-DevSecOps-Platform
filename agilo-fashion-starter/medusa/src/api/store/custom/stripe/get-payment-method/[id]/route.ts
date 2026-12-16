import { MedusaResponse, MedusaStoreRequest } from "@medusajs/framework";
import Stripe from "stripe";

export const GET = async (req: MedusaStoreRequest, res: MedusaResponse) => {
  const stripeApiKey = process.env.STRIPE_API_KEY;

  if (!stripeApiKey) {
    return res.status(503).json({
      message: "Stripe payments are not configured.",
    });
  }

  const stripe = new Stripe(stripeApiKey);
  const { id } = req.params;

  const paymentMethod = await stripe.paymentMethods.retrieve(id);
  res.status(200).json(paymentMethod);
};
