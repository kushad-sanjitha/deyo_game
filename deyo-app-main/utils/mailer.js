import nodemailer from "nodemailer";
import { google } from "googleapis";
import hbs from "nodemailer-express-handlebars";
import path from "path";
import dotenv from "dotenv";

// Load from environment or .env
const {
  EMAIL_USER,
  CLIENT_ID,
  CLIENT_SECRET,
  REFRESH_TOKEN,
} = process.env;

const OAuth2 = google.auth.OAuth2;

const oauth2Client = new OAuth2(
  CLIENT_ID,
  CLIENT_SECRET,
  "https://developers.google.com/oauthplayground"
);

oauth2Client.setCredentials({ refresh_token: REFRESH_TOKEN });

async function createTransporter() {
  const { token } = await oauth2Client.getAccessToken();

  const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
      type: "OAuth2",
      user: EMAIL_USER,
      clientId: CLIENT_ID,
      clientSecret: CLIENT_SECRET,
      refreshToken: REFRESH_TOKEN,
      accessToken: token,
    },
  });

  // Setup handlebars templating
  transporter.use(
    "compile",
    hbs({
      viewEngine: {
        extname: ".handlebars",
        partialsDir: path.resolve("./views/emails"),
        layoutsDir: path.resolve("./views/emails"),
        defaultLayout: false,
      },
      viewPath: path.resolve("./views/emails"),
      extName: ".handlebars",
    })
  );

  return transporter;
}

async function sendTemplatedEmail(to, subject, template, context) {
  const transporter = await createTransporter();
  return transporter.sendMail({
    from: `"DEYO Team" <${EMAIL_USER}>`,
    to,
    subject,
    template,
    context,
  });
}

export default sendTemplatedEmail;
