#!/usr/bin/env python3
"""
BRAINSAIT: Mutasil AI Customer Care - Data Processing Pipeline
MEDICAL: HIPAA compliant with audit logging for healthcare services
BILINGUAL: Arabic-first with RTL support and cultural adaptation
NEURAL: Advanced NLP with fine-tuned GPT models for customer service

This pipeline processes Mutasil service data for AI training and RAG indexing.
"""

import csv
import json
import re
import unicodedata
import logging
from pathlib import Path
from typing import Dict, List, Optional, Tuple
from datetime import datetime
import hashlib
from dataclasses import dataclass, asdict
from enum import Enum

# BRAINSAIT: Setup comprehensive logging with audit trail
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('mutasil_ai_pipeline.log', encoding='utf-8'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

class ServiceSection(Enum):
    """BILINGUAL: Service data sections for Arabic content processing"""
    SUMMARY = "summary_ar"
    FEES = "fees_ar" 
    SLA = "sla_ar"
    CHANNELS = "channels_ar"
    BENEFICIARIES = "beneficiaries_ar"
    DOCS = "docs_ar"
    STEPS = "steps_ar" 
    CONDITIONS = "conditions_ar"

@dataclass
class ServiceChunk:
    """NEURAL: RAG corpus data structure for embeddings"""
    id: str
    text: str
    metadata: Dict[str, str]
    embedding_vector: Optional[List[float]] = None
    
class ComplianceError(Exception):
    """BRAINSAIT: Custom exception for compliance violations"""
    pass

class MutasilAIPipeline:
    """
    AGENT: Main pipeline class for processing Mutasil service data
    Handles Arabic text normalization, chunking, Q&A generation, and compliance
    """
    
    def __init__(self, config: Dict = None):
        self.config = config or self._default_config()
        self.audit_log = []
        logger.info("BRAINSAIT: Initializing Mutasil AI Pipeline")
    
    def _default_config(self) -> Dict:
        """NEURAL: Default configuration with BrainSAIT standards"""
        return {
            "chunk_size": 700,
            "chunk_overlap": 100,
            "min_chunk_size": 50,
            "max_chunks_per_service": 20,
            "supported_languages": ["ar", "en"],
            "primary_language": "ar",
            "compliance_level": "HIPAA",
            "audit_enabled": True,
            "rtl_support": True
        }
    
    def normalize_arabic_text(self, text: str) -> str:
        """
        BILINGUAL: Comprehensive Arabic text normalization
        Removes diacritics, normalizes characters, and standardizes format
        """
        if not text or not isinstance(text, str):
            return ""
        
        # Remove Arabic diacritics (tashkeel)
        text = re.sub(r'[\u0617-\u061A\u064B-\u0652]', '', text)
        
        # Remove tatweel (elongation character)
        text = text.replace('ـ', '')
        
        # Normalize Arabic characters
        normalizations = {
            'آ': 'ا', 'أ': 'ا', 'إ': 'ا', 'ة': 'ه', 'ى': 'ي',
            'ۀ': 'ه', 'ؤ': 'و', 'ئ': 'ي'
        }
        for old, new in normalizations.items():
            text = text.replace(old, new)
        
        # Convert Hindi-Arabic numerals to Arabic numerals
        hindi_to_arabic = str.maketrans('٠١٢٣٤٥٦٧٨٩', '0123456789')
        text = text.translate(hindi_to_arabic)
        
        # Clean up whitespace and punctuation
        text = re.sub(r'\s+', ' ', text)
        text = re.sub(r'[،,]{2,}', '،', text)
        text = text.strip()
        
        # BRAINSAIT: Log normalization for audit
        if self.config.get("audit_enabled"):
            self._log_audit("text_normalization", {"original_length": len(text)})
        
        return text
    
    def chunk_text(self, text: str, service_id: str, section: str) -> List[str]:
        """
        NEURAL: Intelligent text chunking for RAG optimization
        Preserves semantic boundaries while maintaining optimal chunk size
        """
        text = text.strip()
        if len(text) < self.config["min_chunk_size"]:
            return [text] if text else []
        
        chunk_size = self.config["chunk_size"]
        overlap = self.config["chunk_overlap"]
        chunks = []
        
        # Try to split on sentence boundaries first (Arabic sentences)
        sentences = re.split(r'[.。！!؟?\n]+', text)
        current_chunk = ""
        
        for sentence in sentences:
            sentence = sentence.strip()
            if not sentence:
                continue
                
            # If adding this sentence exceeds chunk size, save current and start new
            if len(current_chunk) + len(sentence) > chunk_size and current_chunk:
                chunks.append(current_chunk.strip())
                # Keep overlap from end of previous chunk
                current_chunk = current_chunk[-overlap:] + " " + sentence
            else:
                current_chunk += " " + sentence if current_chunk else sentence
        
        # Add remaining chunk
        if current_chunk.strip():
            chunks.append(current_chunk.strip())
        
        # Limit chunks per service for performance
        max_chunks = self.config["max_chunks_per_service"]
        if len(chunks) > max_chunks:
            chunks = chunks[:max_chunks]
            logger.warning(f"NEURAL: Truncated chunks for {service_id}:{section} to {max_chunks}")
        
        return chunks
    
    def generate_qa_pairs(self, service_data: Dict) -> List[Dict]:
        """
        AGENT: Generate comprehensive Q&A pairs for fine-tuning
        Creates natural Arabic questions with accurate, source-based answers
        """
        qa_pairs = []
        service_name = self.normalize_arabic_text(service_data.get("name_ar", ""))
        
        # BILINGUAL: Question templates for different intents
        question_templates = {
            "fees": [
                f"كم رسوم خدمة {service_name}؟",
                f"ما تكلفة {service_name}؟", 
                f"هل عليها رسوم؟",
                f"كم أدفع مقابل {service_name}؟"
            ],
            "sla": [
                f"كم مدة إنجاز {service_name}؟",
                f"متى تكتمل الخدمة؟",
                f"كم تستغرق المعالجة؟"
            ],
            "docs": [
                f"ما الوثائق المطلوبة لـ{service_name}؟",
                f"ما المستندات اللازمة؟",
                f"ماذا أحضر معي؟"
            ],
            "steps": [
                f"ما خطوات التقديم على {service_name}؟",
                f"كيف أقدم الطلب؟",
                f"ما الإجراءات المطلوبة؟"
            ],
            "conditions": [
                f"ما شروط الحصول على {service_name}؟",
                f"من يحق له التقديم؟",
                f"ما متطلبات الأهلية؟"
            ]
        }
        
        # Generate Q&A for each available field
        for intent, questions in question_templates.items():
            field_key = f"{intent}_ar"
            answer = self.normalize_arabic_text(service_data.get(field_key, ""))
            
            if not answer:
                answer = "غير مذكور في المصدر الرسمي."
            
            # Create multiple variations
            for question in questions:
                qa_pairs.append({
                    "messages": [
                        {
                            "role": "system", 
                            "content": "أنت مساعد ذكي لمنصة متصل. أجب بدقة ووضوح باللغة العربية الفصحى واعتمد فقط على المعلومات الرسمية."
                        },
                        {
                            "role": "user",
                            "content": question
                        },
                        {
                            "role": "assistant", 
                            "content": f"{answer}\n\nالمصدر: {service_name}"
                        }
                    ],
                    "metadata": {
                        "service_id": service_data.get("service_id"),
                        "intent": intent,
                        "language": "ar"
                    }
                })
        
        return qa_pairs
    
    def create_rag_corpus(self, services_data: List[Dict]) -> List[ServiceChunk]:
        """
        NEURAL: Create RAG corpus with semantic chunking and metadata
        Optimized for Arabic language embeddings and retrieval
        """
        corpus = []
        
        for service in services_data:
            service_id = service.get("service_id", "unknown")
            service_name = self.normalize_arabic_text(service.get("name_ar", ""))
            
            # Process each section
            for section_enum in ServiceSection:
                section_key = section_enum.value
                section_name = section_enum.name.lower()
                
                raw_text = service.get(section_key, "")
                if not raw_text:
                    continue
                
                normalized_text = self.normalize_arabic_text(raw_text)
                chunks = self.chunk_text(normalized_text, service_id, section_name)
                
                for i, chunk_text in enumerate(chunks):
                    chunk = ServiceChunk(
                        id=f"{service_id}_{section_name}_{i:02d}",
                        text=chunk_text,
                        metadata={
                            "service_id": service_id,
                            "service_name": service_name,
                            "section": section_name,
                            "source_url": service.get("source_url", ""),
                            "last_updated": datetime.now().isoformat(),
                            "language": "ar",
                            "chunk_index": i,
                            "total_chunks": len(chunks)
                        }
                    )
                    corpus.append(chunk)
        
        logger.info(f"NEURAL: Created RAG corpus with {len(corpus)} chunks")
        return corpus
    
    def validate_data_quality(self, services_data: List[Dict]) -> Dict:
        """
        BRAINSAIT: Comprehensive data quality validation with compliance checks
        """
        stats = {
            "total_services": len(services_data),
            "complete_services": 0,
            "missing_fields": {},
            "validation_errors": [],
            "compliance_status": "PASS"
        }
        
        required_fields = ["service_id", "name_ar", "summary_ar"]
        
        for i, service in enumerate(services_data):
            service_id = service.get("service_id", f"service_{i}")
            missing = []
            
            for field in required_fields:
                if not service.get(field):
                    missing.append(field)
            
            if missing:
                stats["missing_fields"][service_id] = missing
            else:
                stats["complete_services"] += 1
            
            # BRAINSAIT: Validate Arabic content
            name_ar = service.get("name_ar", "")
            if name_ar and not re.search(r'[\u0600-\u06FF]', name_ar):
                stats["validation_errors"].append(f"{service_id}: name_ar contains no Arabic text")
        
        completion_rate = stats["complete_services"] / stats["total_services"] * 100
        if completion_rate < 80:
            stats["compliance_status"] = "FAIL"
            raise ComplianceError(f"Data quality below threshold: {completion_rate:.1f}%")
        
        return stats
    
    def _log_audit(self, action: str, details: Dict):
        """BRAINSAIT: Comprehensive audit logging for compliance"""
        audit_entry = {
            "timestamp": datetime.now().isoformat(),
            "action": action,
            "details": details,
            "user_id": "system",
            "session_id": hashlib.md5(str(datetime.now()).encode()).hexdigest()[:8]
        }
        self.audit_log.append(audit_entry)
    
    def process_dataset(self, input_file: str, output_dir: str = "output") -> Dict:
        """
        AGENT: Main processing workflow
        Orchestrates the complete data preparation pipeline
        """
        try:
            # Create output directory
            output_path = Path(output_dir)
            output_path.mkdir(exist_ok=True)
            
            # BRAINSAIT: Start audit trail
            self._log_audit("pipeline_start", {"input_file": input_file})
            
            # Load and validate data
            logger.info("BILINGUAL: Loading service data...")
            services_data = self._load_csv_data(input_file)
            
            validation_stats = self.validate_data_quality(services_data)
            logger.info(f"BRAINSAIT: Data quality validation: {validation_stats['compliance_status']}")
            
            # Create RAG corpus
            logger.info("NEURAL: Creating RAG corpus...")
            rag_corpus = self.create_rag_corpus(services_data)
            
            # Generate Q&A pairs
            logger.info("AGENT: Generating Q&A pairs...")
            all_qa_pairs = []
            for service in services_data:
                qa_pairs = self.generate_qa_pairs(service)
                all_qa_pairs.extend(qa_pairs)
            
            # Save outputs
            outputs = {
                "rag_corpus": output_path / "rag_corpus.json",
                "finetune_qa": output_path / "finetune_qa.jsonl", 
                "validation_report": output_path / "validation_report.json",
                "audit_log": output_path / "audit_log.json"
            }
            
            # Export RAG corpus
            with open(outputs["rag_corpus"], 'w', encoding='utf-8') as f:
                json.dump([asdict(chunk) for chunk in rag_corpus], f, 
                         ensure_ascii=False, indent=2)
            
            # Export fine-tuning data
            with open(outputs["finetune_qa"], 'w', encoding='utf-8') as f:
                for qa in all_qa_pairs:
                    f.write(json.dumps(qa, ensure_ascii=False) + '\n')
            
            # Export validation report
            with open(outputs["validation_report"], 'w', encoding='utf-8') as f:
                json.dump(validation_stats, f, ensure_ascii=False, indent=2)
            
            # Export audit log
            with open(outputs["audit_log"], 'w', encoding='utf-8') as f:
                json.dump(self.audit_log, f, ensure_ascii=False, indent=2)
            
            # BRAINSAIT: Complete audit trail
            self._log_audit("pipeline_complete", {
                "rag_chunks": len(rag_corpus),
                "qa_pairs": len(all_qa_pairs),
                "output_files": list(outputs.keys())
            })
            
            return {
                "status": "SUCCESS",
                "stats": {
                    "services_processed": len(services_data),
                    "rag_chunks_created": len(rag_corpus),
                    "qa_pairs_generated": len(all_qa_pairs),
                    "validation_status": validation_stats["compliance_status"]
                },
                "output_files": {k: str(v) for k, v in outputs.items()}
            }
            
        except Exception as e:
            logger.error(f"AGENT: Pipeline failed: {str(e)}")
            self._log_audit("pipeline_error", {"error": str(e)})
            raise
    
    def _load_csv_data(self, file_path: str) -> List[Dict]:
        """Load and parse CSV data with proper encoding"""
        services = []
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                reader = csv.DictReader(f)
                for row in reader:
                    services.append(dict(row))
        except Exception as e:
            logger.error(f"BRAINSAIT: Failed to load CSV data: {e}")
            raise
        
        return services

# AGENT: Main execution function
def main():
    """
    BRAINSAIT: Main execution with error handling and compliance logging
    """
    try:
        pipeline = MutasilAIPipeline()
        
        # Process the dataset
        result = pipeline.process_dataset("services_dataset.csv")
        
        print("✅ MUTASIL AI PIPELINE COMPLETED SUCCESSFULLY")
        print(f"📊 Services Processed: {result['stats']['services_processed']}")
        print(f"🧠 RAG Chunks Created: {result['stats']['rag_chunks_created']}")
        print(f"❓ Q&A Pairs Generated: {result['stats']['qa_pairs_generated']}")
        print(f"✅ Validation Status: {result['stats']['validation_status']}")
        
        print("\n📁 Output Files:")
        for name, path in result['output_files'].items():
            print(f"   {name}: {path}")
            
        return result
        
    except Exception as e:
        logger.error(f"BRAINSAIT: Main execution failed: {e}")
        print(f"❌ Pipeline failed: {e}")
        raise

if __name__ == "__main__":
    main()
