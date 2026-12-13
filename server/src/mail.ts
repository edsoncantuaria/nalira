import nodemailer from 'nodemailer';
import type { Config } from './config.js';

export interface Mailer {
  send(to: string, subject: string, text: string, html?: string): Promise<void>;
}

export class MailNotConfigured extends Error {
  constructor() {
    super('smtp_nao_configurado');
  }
}

/** SMTP mailer from environment. Without SMTP_HOST every send fails loudly. */
export function createMailer(config: Config): Mailer {
  return {
    async send(to, subject, text, html) {
      if (!config.smtp) throw new MailNotConfigured();
      const transport = nodemailer.createTransport({
        host: config.smtp.host,
        port: config.smtp.port,
        secure: config.smtp.port === 465,
        auth: config.smtp.user ? { user: config.smtp.user, pass: config.smtp.pass } : undefined,
      });
      await transport.sendMail({ from: config.smtp.from, to, subject, text, html });
    },
  };
}
