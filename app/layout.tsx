import type { Metadata } from 'next'
import '../styles/globals.css'

export const metadata: Metadata = {
  title: 'Mutasil AI - مساعد متصل الذكي',
  description: 'Advanced AI-powered customer service for Saudi government services - خدمات الحكومة الإلكترونية الذكية',
  keywords: 'AI, chatbot, Saudi Arabia, government services, Arabic, customer service',
  authors: [{ name: 'BrainSAIT Team' }],
  viewport: 'width=device-width, initial-scale=1',
  themeColor: [
    { media: '(prefers-color-scheme: light)', color: '#ffffff' },
    { media: '(prefers-color-scheme: dark)', color: '#000000' }
  ],
  manifest: '/manifest.json',
  robots: 'index, follow',
  openGraph: {
    title: 'Mutasil AI - مساعد متصل الذكي',
    description: 'Advanced AI-powered customer service for Saudi government services',
    type: 'website',
    locale: 'ar_SA',
    alternateLocale: 'en_US',
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Mutasil AI - مساعد متصل الذكي',
    description: 'Advanced AI-powered customer service for Saudi government services',
  }
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="ar" dir="rtl" className="h-full">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link rel="icon" href="/favicon.ico" />
        <link rel="apple-touch-icon" href="/apple-touch-icon.png" />
        <meta name="format-detection" content="telephone=no" />
        <meta name="mobile-web-app-capable" content="yes" />
        <meta name="apple-mobile-web-app-capable" content="yes" />
        <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent" />
      </head>
      <body className="h-full font-arabic antialiased">
        <div className="min-h-full">
          {children}
        </div>
      </body>
    </html>
  )
}