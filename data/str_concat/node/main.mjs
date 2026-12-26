// str_concat: s built by += on a string (V8 ropes, flattened on first
// read); fields by split; t by join(";") of the reversed fields.
const N = 10_000_000;

let s = "";
for (let i = 0; i < N; i++) s += `${(i * 7919) % 1000003},`;
const fields = s.split(",");
fields.pop();
let h = 0;
for (const f of fields) h = (h * 31 + f.length + f.charCodeAt(0)) % 1000000007;
const t = fields.reverse().join(";");
let sample = 0;
for (let i = 0; i < t.length; i += 1000) sample += t.charCodeAt(i);
console.log(`len_s ${s.length}\nfields ${fields.length}\nhash ${h}\nlen_t ${t.length}\nsample ${sample}`);
