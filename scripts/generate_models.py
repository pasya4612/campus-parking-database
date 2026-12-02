from pathlib import Path
from xml.etree.ElementTree import Element,SubElement,indent,ElementTree

root=Path(__file__).resolve().parents[1]; file=Element('mxfile',host='app.diagrams.net',type='device',compressed='false')
entities={
 'pengguna': ['PK id_pengguna : INT','nama_pengguna : VARCHAR(100)','no_telepon : VARCHAR(25)'],
 'jenis_kendaraan':['PK id_jenis_kendaraan : INT','nama_jenis : VARCHAR(30)','tarif_per_jam : DECIMAL(12,2)'],
 'kendaraan':['PK no_plat : VARCHAR(20)','UQ no_rangka : VARCHAR(40)','FK jenis_kendaraan_id_jenis : INT','FK pengguna_id_pengguna : INT'],
 'zona_parkir':['PK id_zona : INT','nama_zona : VARCHAR(60)','kapasitas_total : INT','kapasitas : INT','FK jenis_kendaraan_id_jenis : INT'],
 'petugas':['PK id_petugas : INT','nama_petugas : VARCHAR(100)'],
 'transaksi_parkir':['PK id_transaksi : INT','waktu_masuk : DATETIME','waktu_keluar : DATETIME','durasi : INT','tarif : DECIMAL(12,2)','FK kendaraan_no_plat : VARCHAR(20)','FK zona_parkir_id_zona : INT','FK petugas_id_petugas : INT','UQ active_vehicle : VARCHAR(20) (generated)']
}
coords={'pengguna':(40,120),'jenis_kendaraan':(440,120),'petugas':(850,120),'kendaraan':(40,410),'zona_parkir':(850,410),'transaksi_parkir':(440,420)}
rels=[('pengguna','kendaraan','owns'),('jenis_kendaraan','kendaraan','categorizes'),('jenis_kendaraan','zona_parkir','allocates'),('kendaraan','transaksi_parkir','enters'),('zona_parkir','transaksi_parkir','hosts'),('petugas','transaksi_parkir','processes')]
for name,mode in [('ERD',0),('Conceptual Data Model',1),('Physical Data Model',2)]:
 d=SubElement(file,'diagram',name=name,id=name.replace(' ','-')); model=SubElement(d,'mxGraphModel',grid='1',page='1',pageWidth='1400',pageHeight='1000')
 r=SubElement(model,'root');SubElement(r,'mxCell',id='0');SubElement(r,'mxCell',id='1',parent='0')
 title=SubElement(r,'mxCell',id='title',value='Campus Parking — '+name,style='text;html=1;fontSize=25;fontStyle=1;align=left;verticalAlign=middle;',vertex='1',parent='1')
 SubElement(title,'mxGeometry',x='40',y='20',width='1100',height='60',**{'as':'geometry'})
 for t,fields in entities.items():
  x,y=coords[t]
  if mode==1: fields=[s.split(' : ')[0].replace('PK ','').replace('UQ ','') for s in fields if not s.startswith('FK ') and 'active_vehicle' not in s]
  content="<div style='background:#244252;color:white;padding:8px;font-weight:bold;text-align:center'>"+t+"</div>"
  if mode: content+="<div style='text-align:left;padding:8px;line-height:1.7'>"+"<br>".join(fields)+"</div>"
  c=SubElement(r,'mxCell',id=t,value=content,style='rounded=1;whiteSpace=wrap;html=1;fillColor=#F4F8FA;strokeColor=#6D8493;verticalAlign=top;spacing=0;fontSize=13;',vertex='1',parent='1')
  SubElement(c,'mxGeometry',x=str(x),y=str(y),width='370' if t=='transaksi_parkir' else '300',height=str(46+22*len(fields) if mode else 52),**{'as':'geometry'})
 for i,(a,b,label) in enumerate(rels):
  e=SubElement(r,'mxCell',id='edge'+str(i),value='1:N · '+label,source=a,target=b,edge='1',parent='1',style='edgeStyle=orthogonalEdgeStyle;html=1;rounded=1;strokeWidth=2;startArrow=none;endArrow=none;labelBackgroundColor=#FFFFFF;')
  SubElement(e,'mxGeometry',relative='1',**{'as':'geometry'})
indent(file);ElementTree(file).write(root/'models'/'CampusParking.drawio',encoding='utf-8',xml_declaration=True)
