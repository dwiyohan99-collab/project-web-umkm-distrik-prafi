require('dotenv').config();
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');

async function main(){
  const adminPassword = process.env.ADMIN_PASSWORD || 'admin12345';
  const sellerPassword = process.env.SELLER_PASSWORD || 'penjual12345';
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || ''
  });
  const schema = fs.readFileSync(path.join(__dirname,'..','db','schema.sql'),'utf8');
  const statements = schema.split(/;\s*(?:\r?\n|$)/).map(s=>s.trim()).filter(Boolean);
  for(const sql of statements){ await conn.query(sql); }
  await conn.query(`USE \`${process.env.DB_NAME || 'db_umkm'}\``);

  const adminHash = await bcrypt.hash(adminPassword, 12);
  const sellerHash = await bcrypt.hash(sellerPassword, 12);
  await conn.query(`INSERT INTO users (name,email,password,role,status) VALUES (?,?,?,?,?) ON DUPLICATE KEY UPDATE name=VALUES(name),password=VALUES(password),role=VALUES(role),status=VALUES(status)`,['Administrator','admin@prafi.test',adminHash,'admin','aktif']);
  await conn.query(`INSERT INTO users (name,email,password,role,status) VALUES (?,?,?,?,?) ON DUPLICATE KEY UPDATE name=VALUES(name),password=VALUES(password),role=VALUES(role),status=VALUES(status)`,['Penjual Demo','penjual@prafi.test',sellerHash,'penjual','aktif']);

  const districts = ['Prafi','Manokwari','Warmare'];
  for(const d of districts){ await conn.query(`INSERT INTO distrik (nama_distrik,deskripsi) VALUES (?,?) ON DUPLICATE KEY UPDATE nama_distrik=VALUES(nama_distrik)`,[d,`Wilayah ${d}`]); }
  const cats = [
    ['Makanan & Minuman','🍜'],['Fashion','👕'],['Kerajinan','🧶'],['Jasa','🛠️']
  ];
  for(const [n,i] of cats){ await conn.query(`INSERT INTO kategori (nama_kategori,icon) VALUES (?,?) ON DUPLICATE KEY UPDATE icon=VALUES(icon)`,[n,i]); }

  const [[seller]] = await conn.query(`SELECT id FROM users WHERE email='penjual@prafi.test' LIMIT 1`);
  const [[district]] = await conn.query(`SELECT id FROM distrik WHERE nama_distrik='Prafi' LIMIT 1`);
  const [[food]] = await conn.query(`SELECT id FROM kategori WHERE nama_kategori='Makanan & Minuman' LIMIT 1`);
  const [[fashion]] = await conn.query(`SELECT id FROM kategori WHERE nama_kategori='Fashion' LIMIT 1`);
  const [[craft]] = await conn.query(`SELECT id FROM kategori WHERE nama_kategori='Kerajinan' LIMIT 1`);
  const [[service]] = await conn.query(`SELECT id FROM kategori WHERE nama_kategori='Jasa' LIMIT 1`);

  const [umkmRows] = await conn.query(`SELECT id FROM umkm WHERE nama_umkm='Keripik Prafi Jaya' LIMIT 1`);
  let umkmId;
  if(!umkmRows.length){
    const [r] = await conn.query(`INSERT INTO umkm (user_id,distrik_id,nama_umkm,nama_pemilik,deskripsi,alamat,no_whatsapp,status_verifikasi) VALUES (?,?,?,?,?,?,?,?)`,[seller.id,district.id,'Keripik Prafi Jaya','Penjual Demo','Keripik pisang dan singkong khas Distrik Prafi.','Distrik Prafi, Papua Barat','628123456789','disetujui']);
    umkmId=r.insertId;
  } else umkmId=umkmRows[0].id;

  const products = [
    [umkmId,food.id,'Keripik Pisang Original','Keripik pisang renyah khas Prafi.',15000,100,'gram','aktif'],
    [umkmId,food.id,'Keripik Singkong Pedas','Keripik singkong dengan rasa pedas.',18000,80,'gram','aktif']
  ];
  for(const p of products){ await conn.query(`INSERT INTO produk (umkm_id,kategori_id,nama_produk,deskripsi,harga,stok,satuan,status) SELECT ?,?,?,?,?,?,?,? WHERE NOT EXISTS (SELECT 1 FROM produk WHERE nama_produk=? AND umkm_id=?)`,[...p,p[2],umkmId]); }
  await conn.query(`INSERT INTO marketplace_penjual (umkm_id,platform,nama_toko,url,status) SELECT ?,?,?,?,? WHERE NOT EXISTS (SELECT 1 FROM marketplace_penjual WHERE umkm_id=? AND platform=?)`,[umkmId,'whatsapp','WhatsApp Penjual','https://wa.me/628123456789','aktif',umkmId,'whatsapp']);
  await conn.query(`INSERT INTO marketplace_penjual (umkm_id,platform,nama_toko,url,status) SELECT ?,?,?,?,? WHERE NOT EXISTS (SELECT 1 FROM marketplace_penjual WHERE umkm_id=? AND platform=?)`,[umkmId,'shopee','Toko Prafi','https://shopee.co.id/','aktif',umkmId,'shopee']);
  await conn.query(`INSERT INTO tentang_kami (judul,isi) SELECT ?,? WHERE NOT EXISTS (SELECT 1 FROM tentang_kami)`,['Web UMKM Distrik Prafi','Platform direktori dan katalog UMKM Distrik Prafi.']);
  await conn.query(`INSERT INTO kontak (alamat,email,telepon) SELECT ?,?,? WHERE NOT EXISTS (SELECT 1 FROM kontak)`,['Distrik Prafi, Papua Barat','admin@prafi.test','08123456789']);
  await conn.query(`INSERT INTO pengumuman (judul,isi,status,published_at) SELECT ?,?,?,NOW() WHERE NOT EXISTS (SELECT 1 FROM pengumuman)`,['Selamat Datang','Selamat datang di Web UMKM Distrik Prafi.','aktif']);

  console.log('Database siap.');
  console.log('Admin  : admin@prafi.test / ' + adminPassword);
  console.log('Penjual: penjual@prafi.test / ' + sellerPassword);
  await conn.end();
}
main().catch(e=>{console.error(e);process.exit(1)});
