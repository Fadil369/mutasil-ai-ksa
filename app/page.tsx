'use client'

import { useState } from 'react'
import { motion } from 'framer-motion'
import { 
  MessageCircle, Shield, Zap, Brain, Database, Users, 
  Award, Clock, ArrowRight, Play, Bot, CheckCircle, Lock
} from 'lucide-react'

export default function HomePage() {
  const [chatStarted, setChatStarted] = useState(false)

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-900 via-blue-900 to-purple-900 text-white">
      {/* Background Effects */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-blue-500/10 rounded-full blur-3xl"></div>
        <div className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-purple-500/10 rounded-full blur-3xl"></div>
      </div>

      {/* Navigation */}
      <nav className="relative z-50 bg-white/5 backdrop-blur-xl border-b border-white/10">
        <div className="container mx-auto px-6 py-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-4 rtl:space-x-reverse">
              <div className="w-12 h-12 bg-gradient-to-r from-blue-600 to-purple-600 rounded-xl flex items-center justify-center">
                <Brain className="w-6 h-6 text-white" />
              </div>
              <div>
                <h1 className="text-xl font-bold text-white">متصل AI</h1>
                <p className="text-xs text-gray-300">مدعوم بـ BrainSAIT</p>
              </div>
            </div>
            
            <div className="flex items-center space-x-4 rtl:space-x-reverse">
              <div className="flex items-center space-x-2 rtl:space-x-reverse text-xs text-gray-300">
                <Lock className="w-3 h-3" />
                <span>HIPAA Compliant</span>
              </div>
              <button className="px-4 py-2 text-sm bg-white/10 hover:bg-white/20 rounded-lg transition-all">
                تسجيل الدخول
              </button>
              <button className="px-4 py-2 text-sm bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 rounded-lg font-medium transition-all">
                ابدأ الآن
              </button>
            </div>
          </div>
        </div>
      </nav>

      {/* Hero Section */}
      <section className="relative z-10 pt-20 pb-16">
        <div className="container mx-auto px-6">
          <div className="max-w-4xl mx-auto text-center">
            <div className="inline-flex items-center px-4 py-2 bg-blue-600/20 rounded-full border border-blue-500/30 mb-8">
              <span className="text-sm text-blue-300">منصة BrainSAIT للذكاء الاصطناعي الطبي</span>
            </div>
            
            <h1 className="text-5xl md:text-6xl font-bold mb-6 leading-tight">
              <span className="block text-white mb-2">مساعدك الذكي</span>
              <span className="block bg-gradient-to-r from-blue-400 via-purple-400 to-cyan-400 bg-clip-text text-transparent">
                للخدمات الصحية
              </span>
            </h1>
            
            <p className="text-xl text-gray-200 mb-10 leading-relaxed max-w-3xl mx-auto">
              منصة متقدمة للذكاء الاصطناعي الطبي مع التوافق الكامل مع معايير 
              <span className="text-blue-400 font-semibold"> FHIR R4 </span>
              و
              <span className="text-purple-400 font-semibold"> NPHIES</span>
            </p>

            <div className="flex flex-col sm:flex-row gap-4 justify-center items-center mb-12">
              <button
                onClick={() => setChatStarted(true)}
                className="px-8 py-4 bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 rounded-xl font-semibold text-lg shadow-xl transition-all duration-300 flex items-center space-x-3 rtl:space-x-reverse"
              >
                <MessageCircle className="w-5 h-5" />
                <span>ابدأ الاستشارة الطبية</span>
                <ArrowRight className="w-4 h-4" />
              </button>
              
              <button className="px-8 py-4 bg-white/10 hover:bg-white/20 backdrop-blur-sm rounded-xl font-semibold text-lg border border-white/20 transition-all duration-300 flex items-center space-x-3 rtl:space-x-reverse">
                <Play className="w-5 h-5" />
                <span>عرض النظام التوضيحي</span>
              </button>
            </div>

            {/* Stats */}
            <div className="grid grid-cols-2 md:grid-cols-4 gap-6">
              <div className="text-center p-6 bg-white/5 backdrop-blur-sm rounded-xl border border-white/10">
                <Users className="w-6 h-6 mx-auto mb-3 text-blue-400" />
                <div className="text-2xl font-bold text-white mb-1">3.2M+</div>
                <div className="text-sm text-gray-300">مستخدم نشط</div>
              </div>
              <div className="text-center p-6 bg-white/5 backdrop-blur-sm rounded-xl border border-white/10">
                <Award className="w-6 h-6 mx-auto mb-3 text-green-400" />
                <div className="text-2xl font-bold text-white mb-1">99.8%</div>
                <div className="text-sm text-gray-300">دقة طبية</div>
              </div>
              <div className="text-center p-6 bg-white/5 backdrop-blur-sm rounded-xl border border-white/10">
                <Clock className="w-6 h-6 mx-auto mb-3 text-purple-400" />
                <div className="text-2xl font-bold text-white mb-1">24/7</div>
                <div className="text-sm text-gray-300">متاح دائماً</div>
              </div>
              <div className="text-center p-6 bg-white/5 backdrop-blur-sm rounded-xl border border-white/10">
                <Zap className="w-6 h-6 mx-auto mb-3 text-yellow-400" />
                <div className="text-2xl font-bold text-white mb-1">&lt;0.5s</div>
                <div className="text-sm text-gray-300">زمن الاستجابة</div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section className="relative z-10 py-16 bg-white/5 backdrop-blur-sm">
        <div className="container mx-auto px-6">
          <div className="text-center mb-12">
            <h2 className="text-4xl font-bold mb-4 text-white">قدرات BrainSAIT الطبية</h2>
            <p className="text-xl text-gray-300 max-w-2xl mx-auto">
              منصة متكاملة للذكاء الاصطناعي الطبي مع وكلاء متخصصين
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-8 max-w-5xl mx-auto">
            <div className="p-8 bg-white/5 backdrop-blur-sm rounded-2xl border border-white/10 hover:bg-white/10 transition-all">
              <div className="w-16 h-16 bg-gradient-to-r from-blue-600 to-cyan-500 rounded-2xl flex items-center justify-center mb-6">
                <Brain className="w-8 h-8 text-white" />
              </div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-2xl font-bold text-white">الذكاء الاصطناعي الطبي</h3>
                <span className="text-xs px-2 py-1 bg-blue-600/20 text-blue-300 rounded-full">CLINICALLINC</span>
              </div>
              <p className="text-gray-300">تقنية GPT-4 المتخصصة في المجال الصحي مع دعم FHIR R4</p>
            </div>

            <div className="p-8 bg-white/5 backdrop-blur-sm rounded-2xl border border-white/10 hover:bg-white/10 transition-all">
              <div className="w-16 h-16 bg-gradient-to-r from-purple-600 to-pink-500 rounded-2xl flex items-center justify-center mb-6">
                <Database className="w-8 h-8 text-white" />
              </div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-2xl font-bold text-white">قاعدة البيانات المتوافقة</h3>
                <span className="text-xs px-2 py-1 bg-purple-600/20 text-purple-300 rounded-full">HEALTHCARELINC</span>
              </div>
              <p className="text-gray-300">أكثر من 25,000 خدمة مع التوافق الكامل مع معايير NPHIES</p>
            </div>

            <div className="p-8 bg-white/5 backdrop-blur-sm rounded-2xl border border-white/10 hover:bg-white/10 transition-all">
              <div className="w-16 h-16 bg-gradient-to-r from-red-600 to-orange-500 rounded-2xl flex items-center justify-center mb-6">
                <Shield className="w-8 h-8 text-white" />
              </div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-2xl font-bold text-white">الأمان والخصوصية</h3>
                <span className="text-xs px-2 py-1 bg-red-600/20 text-red-300 rounded-full">COMPLIANCELINC</span>
              </div>
              <p className="text-gray-300">حماية متقدمة للبيانات الصحية مع التشفير الطبي المعتمد</p>
            </div>

            <div className="p-8 bg-white/5 backdrop-blur-sm rounded-2xl border border-white/10 hover:bg-white/10 transition-all">
              <div className="w-16 h-16 bg-gradient-to-r from-green-600 to-emerald-500 rounded-2xl flex items-center justify-center mb-6">
                <Zap className="w-8 h-8 text-white" />
              </div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-2xl font-bold text-white">المراقبة الذكية</h3>
                <span className="text-xs px-2 py-1 bg-green-600/20 text-green-300 rounded-full">MASTERLINC</span>
              </div>
              <p className="text-gray-300">نظام مراقبة متقدم للخدمات الصحية مع التحليل الفوري</p>
            </div>
          </div>
        </div>
      </section>

      {/* Services Section */}
      <section className="relative z-10 py-16">
        <div className="container mx-auto px-6">
          <div className="max-w-4xl mx-auto">
            <div className="text-center mb-12">
              <h2 className="text-4xl font-bold mb-4 text-white">الخدمات الطبية المتاحة</h2>
              <p className="text-xl text-gray-300">جميع الخدمات الصحية والحكومية مع التوافق الكامل مع معايير FHIR</p>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {[
                { icon: '🛂', title: 'خدمات الهوية والجوازات', fhir: 'administrative' },
                { icon: '🏥', title: 'الخدمات الصحية والتأمين', fhir: 'clinical' },
                { icon: '🏛️', title: 'الخدمات الحكومية العامة', fhir: 'administrative' },
                { icon: '💼', title: 'خدمات الأعمال والاستثمار', fhir: 'financial' },
                { icon: '🎓', title: 'الخدمات التعليمية', fhir: 'educational' },
                { icon: '🚗', title: 'خدمات المرور والنقل', fhir: 'transport' }
              ].map((service, index) => (
                <div key={index} className="flex items-center p-6 bg-white/5 backdrop-blur-sm rounded-xl border border-white/10 hover:bg-white/10 transition-all">
                  <div className="text-2xl ml-4">{service.icon}</div>
                  <div className="flex-1">
                    <h4 className="text-lg font-semibold text-white mb-1">{service.title}</h4>
                    <div className="flex items-center space-x-2 rtl:space-x-reverse">
                      <span className="text-xs px-2 py-1 bg-green-600/20 text-green-300 rounded-full">
                        FHIR: {service.fhir}
                      </span>
                      <CheckCircle className="w-4 h-4 text-green-400" />
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="relative z-10 py-16">
        <div className="container mx-auto px-6">
          <div className="max-w-4xl mx-auto text-center bg-gradient-to-r from-blue-600/20 to-purple-600/20 backdrop-blur-xl rounded-3xl p-12 border border-white/10">
            <h2 className="text-4xl font-bold mb-6 text-white">جاهز للمستقبل الطبي؟</h2>
            <p className="text-xl text-gray-300 mb-10 max-w-2xl mx-auto">
              انضم إلى أكثر من 3.2 مليون مستخدم يثقون في BrainSAIT للخدمات الصحية الذكية
            </p>
            
            <button
              onClick={() => setChatStarted(true)}
              className="px-10 py-5 bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 rounded-2xl font-bold text-xl shadow-2xl transition-all duration-300 flex items-center space-x-4 rtl:space-x-reverse mx-auto"
            >
              <span>ابدأ رحلتك الطبية</span>
              <ArrowRight className="w-5 h-5" />
            </button>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="relative z-10 py-12 border-t border-white/10 bg-white/5 backdrop-blur-sm">
        <div className="container mx-auto px-6">
          <div className="text-center">
            <div className="flex items-center justify-center space-x-3 rtl:space-x-reverse mb-4">
              <div className="w-10 h-10 bg-gradient-to-r from-blue-600 to-purple-600 rounded-xl flex items-center justify-center">
                <Brain className="w-5 h-5 text-white" />
              </div>
              <span className="text-xl font-bold text-white">متصل AI</span>
            </div>
            <p className="text-gray-400 mb-2">مدعوم بتقنية BrainSAIT الطبية المتطورة</p>
            <div className="flex items-center justify-center space-x-4 rtl:space-x-reverse text-xs text-gray-500 mb-2">
              <span>HIPAA Compliant</span>
              <span>•</span>
              <span>FHIR R4 Compatible</span>
              <span>•</span>
              <span>NPHIES Certified</span>
            </div>
            <p className="text-sm text-gray-500">© 2024 BrainSAIT. جميع الحقوق محفوظة.</p>
          </div>
        </div>
      </footer>

      {/* Chat Modal */}
      {chatStarted && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4" onClick={() => setChatStarted(false)}>
          <div className="bg-gray-900/95 backdrop-blur-xl rounded-3xl p-8 max-w-2xl w-full border border-white/20" onClick={(e) => e.stopPropagation()}>
            <div className="text-center mb-8">
              <div className="w-16 h-16 bg-gradient-to-r from-blue-600 to-purple-600 rounded-2xl flex items-center justify-center mx-auto mb-4">
                <Bot className="w-8 h-8 text-white" />
              </div>
              <h3 className="text-2xl font-bold mb-2 text-white">مرحباً بك في BrainSAIT</h3>
              <p className="text-gray-400">اختر نوع الخدمة الطبية التي تحتاجها</p>
              <div className="flex items-center justify-center space-x-2 rtl:space-x-reverse mt-2 text-xs text-gray-500">
                <Lock className="w-3 h-3" />
                <span>محمي بتشفير HIPAA</span>
              </div>
            </div>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-6">
              {[
                '🛂 خدمات الهوية والجوازات',
                '🏥 الخدمات الصحية والتأمين',
                '🏛️ الخدمات الحكومية العامة',
                '💼 خدمات الأعمال والاستثمار',
                '🎓 الخدمات التعليمية',
                '🚗 خدمات المرور والنقل'
              ].map((service, index) => (
                <button key={index} className="p-4 bg-white/5 hover:bg-white/10 rounded-xl text-right transition-all border border-white/10 hover:border-white/20">
                  <span className="text-sm">{service}</span>
                </button>
              ))}
            </div>
            
            <div className="text-center">
              <button onClick={() => setChatStarted(false)} className="px-6 py-2 bg-white/10 hover:bg-white/20 rounded-lg transition-all text-white">
                إغلاق
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
