(() => {
 const client = window.supabase.createClient(window.SELLORA_SUPABASE_URL, window.SELLORA_SUPABASE_ANON_KEY);
 const msg = document.getElementById('message');
 const reg = document.getElementById('registerForm');
 const login = document.getElementById('loginForm');
 if(reg) reg.addEventListener('submit', async e => {e.preventDefault(); msg.textContent='Creating your account…'; const name=document.getElementById('name').value.trim(); const email=document.getElementById('email').value.trim(); const password=document.getElementById('password').value; const {data,error}=await client.auth.signUp({email,password,options:{data:{full_name:name}}}); if(error){msg.textContent=error.message;return;} msg.textContent=data.session?'Account created. Opening your workspace…':'Check your email to confirm your account, then sign in.'; if(data.session) location.href='dashboard.html';});
 if(login) login.addEventListener('submit', async e => {e.preventDefault();msg.textContent='Signing in…';const {error}=await client.auth.signInWithPassword({email:document.getElementById('email').value.trim(),password:document.getElementById('password').value});if(error){msg.textContent=error.message;return;}location.href='dashboard.html';});
})();
