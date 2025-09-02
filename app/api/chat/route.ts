import { NextRequest, NextResponse } from 'next/server';

export async function POST(request: NextRequest) {
  try {
    const { message, language = 'ar' } = await request.json();

    if (!message) {
      return NextResponse.json(
        { error: 'Message is required' },
        { status: 400 }
      );
    }

    // Simple response logic (replace with AI model integration)
    const response = processMessage(message, language);

    return NextResponse.json({
      response,
      timestamp: new Date().toISOString(),
      language
    });
  } catch (error) {
    console.error('Chat API error:', error);
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    );
  }
}

function processMessage(message: string, language: string): string {
  const messageLower = message.toLowerCase();

  // Simple keyword matching
  if (messageLower.includes('جواز') || messageLower.includes('passport')) {
    return language === 'ar' 
      ? 'خدمات الجوازات متاحة: تجديد الجواز، إصدار جواز جديد، تأشيرات السفر'
      : 'Passport services available: Renewal, New passport, Travel visas';
  }
  
  if (messageLower.includes('أحوال') || messageLower.includes('civil')) {
    return language === 'ar'
      ? 'خدمات الأحوال المدنية: شهادات الميلاد، الوفاة، الزواج، والطلاق'
      : 'Civil affairs services: Birth, death, marriage, and divorce certificates';
  }
  
  if (messageLower.includes('عمل') || messageLower.includes('labor')) {
    return language === 'ar'
      ? 'خدمات وزارة العمل: تصاريح العمل، التأمينات الاجتماعية، حقوق العمال'
      : 'Ministry of Labor services: Work permits, social insurance, workers rights';
  }

  // Default response
  return language === 'ar'
    ? 'مرحباً بك في متصل AI. يمكنني مساعدتك في الخدمات الحكومية مثل الجوازات، الأحوال المدنية، ووزارة العمل. كيف يمكنني مساعدتك؟'
    : 'Welcome to Mutasil AI. I can help you with government services like passports, civil affairs, and labor ministry. How can I assist you?';
}
