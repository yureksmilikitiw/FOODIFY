USE foodify;

UPDATE produk SET gambar = CASE nama
  WHEN 'Nasi Goreng Spesial' THEN '/uploads/nasi-goreng.jpg'
  WHEN 'Ayam Geprek' THEN '/uploads/ayam-geprek.jpg'
  WHEN 'Bakso Kuah' THEN '/uploads/mie-ayam.jpg'
  WHEN 'Mie Goreng' THEN '/uploads/mie-ayam.jpg'
  WHEN 'Sate Ayam' THEN '/uploads/sate-ayam.jpg'
  WHEN 'Martabak Telur' THEN '/uploads/martabak.jpg'
  WHEN 'Es Teh Manis' THEN '/uploads/es-teh-lemon.jpg'
  WHEN 'Jus Jeruk' THEN '/uploads/jus-mangga.jpg'
  WHEN 'Es Cokelat' THEN '/uploads/es-cokelat.jpg'
  WHEN 'Jus Alpukat' THEN '/uploads/jus-mangga.jpg'
  WHEN 'Kopi Susu' THEN '/uploads/es-cokelat.jpg'
  WHEN 'Jus Mangga' THEN '/uploads/jus-mangga.jpg'
  ELSE gambar
END
WHERE nama IN (
  'Nasi Goreng Spesial','Ayam Geprek','Bakso Kuah','Mie Goreng',
  'Sate Ayam','Martabak Telur','Es Teh Manis','Jus Jeruk',
  'Es Cokelat','Jus Alpukat','Kopi Susu','Jus Mangga'
);
