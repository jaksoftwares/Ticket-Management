import "jsr:@supabase/functions-js/edge-runtime.d.ts";

declare const Deno: any;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, PUT, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, X-Client-Info, Apikey",
};

interface TicketConfirmationRequest {
  email: string;
  name: string;
  ticket_number: string;
  subject: string;
}

  // @ts-expect-error Deno is available in Supabase Edge Runtime
  Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    const { email, name, ticket_number, subject }: TicketConfirmationRequest = await req.json();

    const emailHtml = `
      <!DOCTYPE html>
      <html>
        <head>
          <meta charset="utf-8">
          <style>
            body {
              font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
              line-height: 1.6;
              color: #333;
              max-width: 600px;
              margin: 0 auto;
              padding: 20px;
            }
            .header {
              background: linear-gradient(135deg, #2563eb 0%, #1e40af 100%);
              color: white;
              padding: 30px;
              border-radius: 10px 10px 0 0;
              text-align: center;
            }
            .content {
              background: #ffffff;
              padding: 30px;
              border: 1px solid #e5e7eb;
              border-top: none;
            }
            .ticket-number {
              background: #eff6ff;
              border: 2px solid #2563eb;
              padding: 15px;
              border-radius: 8px;
              text-align: center;
              margin: 20px 0;
            }
            .ticket-number strong {
              font-size: 24px;
              color: #2563eb;
              font-family: monospace;
            }
            .info-box {
              background: #f9fafb;
              padding: 15px;
              border-radius: 8px;
              margin: 15px 0;
            }
            .footer {
              background: #f9fafb;
              padding: 20px;
              border-radius: 0 0 10px 10px;
              text-align: center;
              font-size: 12px;
              color: #6b7280;
              border: 1px solid #e5e7eb;
              border-top: none;
            }
            .button {
              display: inline-block;
              background: #2563eb;
              color: white;
              padding: 12px 30px;
              text-decoration: none;
              border-radius: 6px;
              margin: 20px 0;
            }
          </style>
        </head>
        <body>
          <div class="header">
            <h1 style="margin: 0; font-size: 28px;">Dovepeak Digital Solutions</h1>
            <p style="margin: 10px 0 0 0; opacity: 0.9;">Service Request Confirmation</p>
          </div>
          
          <div class="content">
            <p>Dear ${name},</p>
            
            <p>Thank you for submitting your service request. We have successfully received your ticket and our team will review it shortly.</p>
            
            <div class="ticket-number">
              <p style="margin: 0 0 10px 0; color: #6b7280; font-size: 14px;">Your Ticket Number</p>
              <strong>${ticket_number}</strong>
            </div>
            
            <div class="info-box">
              <p style="margin: 0 0 10px 0;"><strong>Subject:</strong></p>
              <p style="margin: 0; color: #4b5563;">${subject}</p>
            </div>
            
            <p>Please keep this ticket number for your records. You can reference it when following up on your request.</p>
            
            <p style="margin-top: 25px;"><strong>What happens next?</strong></p>
            <ul style="color: #4b5563;">
              <li>Our support team will review your request</li>
              <li>We'll reach out to you via email or phone</li>
              <li>You'll receive updates as we work on your ticket</li>
            </ul>
            
            <p>If you have any urgent concerns, please don't hesitate to contact us directly.</p>
          </div>
          
          <div class="footer">
            <p style="margin: 0;"><strong>Dovepeak Digital Solutions</strong></p>
            <p style="margin: 5px 0 0 0;">Professional IT Services & Support</p>
            <p style="margin: 10px 0 0 0;">This is an automated message. Please do not reply to this email.</p>
          </div>
        </body>
      </html>
    `;

    console.log(`Sending confirmation email to ${email} for ticket ${ticket_number}`);

    const emailResponse = await fetch(`${Deno.env.get("SUPABASE_URL")}/auth/v1/admin/send-email`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        email,
        subject: "Service Request Confirmation - Ticket #" + ticket_number,
        html: emailHtml,
      }),
    });

    if (!emailResponse.ok) {
      const errorText = await emailResponse.text();
      console.error('Error sending email:', errorText);
      throw new Error('Failed to send email');
    }

    console.log('Email sent successfully');

    return new Response(
      JSON.stringify({
        success: true,
        message: 'Confirmation email sent successfully',
        ticket_number
      }),
      {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  } catch (error) {
    console.error('Error in send-ticket-confirmation:', error);

    const errorMessage = error instanceof Error ? error.message : 'Failed to send confirmation email';

    return new Response(
      JSON.stringify({
        success: false,
        error: errorMessage
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  }
});