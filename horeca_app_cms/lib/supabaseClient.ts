import { createClient } from '@supabase/supabase-js';

const supabaseUrl = 'https://ldwsqkgakvnfiyntwwai.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxkd3Nxa2dha3ZuZml5bnR3d2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyNzg1MDMsImV4cCI6MjA3NTg1NDUwM30.Gn-gAtYi4lkWoc2Mcky6mRHrMTqofvnZ213tsE_8qVk';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
