import { createClient } from '@supabase/supabase-js'
import { CONFIG } from './config'

// ✅ সব credentials config.ts থেকে আসছে
// শুধু config.ts ফাইলে পরিবর্তন করলেই সব জায়গায় হয়ে যাবে!
export const supabase = createClient(
  CONFIG.supabase.url, 
  CONFIG.supabase.anonKey
)

// Helper function to generate unique ID
export function generateId(): string {
  return Math.random().toString(36).substring(2, 15) + Math.random().toString(36).substring(2, 15)
}

// Export as db for compatibility
export const db = supabase
