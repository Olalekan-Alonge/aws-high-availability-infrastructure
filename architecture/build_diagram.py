"""Build the deployed architecture from selected official AWS SVG assets (stdlib only)."""
from pathlib import Path
import base64, html, json, xml.etree.ElementTree as ET, zipfile
ROOT=Path(__file__).resolve().parent
archive=Path('/private/tmp/retail-aws-icons.zip')
icons={'ec2':'Arch_Amazon-EC2_64.svg','asg':'Arch_Amazon-EC2-Auto-Scaling_64.svg','waf':'Arch_AWS-WAF_64.svg','acm':'Arch_AWS-Certificate-Manager_64.svg','s3':'Arch_Amazon-Simple-Storage-Service_64.svg','cw':'Arch_Amazon-CloudWatch_64.svg','sns':'Arch_Amazon-Simple-Notification-Service_64.svg','ssm':'Arch_AWS-Systems-Manager_64.svg','iam':'Arch_AWS-Identity-and-Access-Management_64.svg','alb':'Res_Elastic-Load-Balancing_Application-Load-Balancer_48.svg','nat':'Res_Amazon-VPC_NAT-Gateway_48.svg','igw':'Res_Amazon-VPC_Internet-Gateway_48.svg','cloud':'AWS-Cloud-logo_32.svg','user':'Res_User_48_Light.svg'}
if archive.exists():
 z=zipfile.ZipFile(archive)
 for key,name in icons.items():
  match=next(n for n in z.namelist() if not n.startswith('__MACOSX') and n.split('/')[-1]==name)
  (ROOT/'assets/aws'/f'{key}.svg').write_bytes(z.read(match))
W,H=1800,1350
svg=[f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><rect width="100%" height="100%" fill="white"/>']
mx=ET.Element('mxfile',host='app.diagrams.net'); dia=ET.SubElement(mx,'diagram',name='Deployed architecture'); model=ET.SubElement(dia,'mxGraphModel',page='1',pageWidth=str(W),pageHeight=str(H),grid='1'); root=ET.SubElement(model,'root');ET.SubElement(root,'mxCell',id='0');ET.SubElement(root,'mxCell',id='1',parent='0');counter=1
ink='#232F3E';purple='#7B42BC';green='#248B57';orange='#D87915';blue='#2774AE'
def cell(x,y,w,h,value,style):
 global counter
 counter+=1;c=ET.SubElement(root,'mxCell',id=str(counter),value=value,style=style,vertex='1',parent='1');ET.SubElement(c,'mxGeometry',x=str(x),y=str(y),width=str(w),height=str(h),attrib={'as':'geometry'});return c

def box(x,y,w,h,color='#D5DCE3',fill='white',dash=False):
 svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{fill}" stroke="{color}" stroke-width="2"'+(' stroke-dasharray="8 6"' if dash else '')+'/>')
 cell(x,y,w,h,'',f'rounded=0;fillColor={fill};strokeColor={color};strokeWidth=2;dashed={int(dash)};')
def text(x,y,s,size=20,color=ink,bold=False):
 svg.append(f'<text x="{x}" y="{y}" font-family="Arial,Helvetica,sans-serif" font-size="{size}" fill="{color}" font-weight="{700 if bold else 400}">{html.escape(s)}</text>')
 cell(x,y-size, max(60,len(s)*size*.59),size+8,s,f'text;html=0;align=left;verticalAlign=middle;whiteSpace=wrap;fontFamily=Arial;fontSize={size};fontColor={color};fontStyle={int(bold)};strokeColor=none;fillColor=none;')
def icon(key,x,y,size=56):
 data=(ROOT/'assets/aws'/f'{key}.svg').read_bytes();b=base64.b64encode(data).decode()
 svg.append(f'<image x="{x}" y="{y}" width="{size}" height="{size}" xlink:href="data:image/svg+xml;base64,{b}"/>')
 cell(x,y,size,size,'',f'shape=image;imageAspect=1;aspect=fixed;image=data:image/svg+xml,{b};')
def line(points,color=ink,dash=False,arrow=True):
 p=' '.join(f'{x},{y}' for x,y in points);svg.append(f'<polyline points="{p}" fill="none" stroke="{color}" stroke-width="2.5"'+(' stroke-dasharray="7 5"' if dash else '')+'/>')
 if arrow:
  (x0,y0),(x,y)=points[-2:];import math;a=math.atan2(y-y0,x-x0);q=[(x,y),(x-11*math.cos(a-.45),y-11*math.sin(a-.45)),(x-11*math.cos(a+.45),y-11*math.sin(a+.45))];svg.append('<polygon points="'+' '.join(f'{a},{b}' for a,b in q)+f'" fill="{color}"/>')
 global counter
 counter+=1;c=ET.SubElement(root,'mxCell',id=str(counter),style=f'edgeStyle=none;strokeColor={color};strokeWidth=2;dashed={int(dash)};endArrow={"block" if arrow else "none"};',edge='1',parent='1');g=ET.SubElement(c,'mxGeometry',relative='1',attrib={'as':'geometry'});ET.SubElement(g,'mxPoint',x=str(points[0][0]),y=str(points[0][1]),attrib={'as':'sourcePoint'});ET.SubElement(g,'mxPoint',x=str(points[-1][0]),y=str(points[-1][1]),attrib={'as':'targetPoint'});a=ET.SubElement(g,'Array',attrib={'as':'points'});
 for x,y in points[1:-1]:ET.SubElement(a,'mxPoint',x=str(x),y=str(y))

def service(key,x,y,title,sub):
 icon(key,x,y);text(x+74,y+23,title,21,bold=True)
 for i,s in enumerate(sub):text(x+74,y+49+i*23,s,17)
text(60,60,'Atelier Nord - Retail E-Commerce | Deployed AWS Architecture',36,bold=True)
text(60,94,'shop.lexyalonge.dev  •  US East (Ohio), us-east-2  •  Evidence baseline: December 2, 2026',19,color='#566573')
icon('user',100,145);text(174,169,'Customers / browser',22,bold=True);text(174,197,'HTTPS storefront',18)
box(690,135,480,90,fill='#F5F7FA');text(715,168,'Dynadot DNS — outside AWS',22,bold=True);text(715,197,'shop CNAME → ALB DNS name',18)
line([(400,175),(675,175)],blue,True);text(445,157,'DNS lookup',16,blue)
text(1240,162,'External page assets',20,bold=True);text(1240,190,'Tailwind CDN · Google Fonts · Unsplash',17);text(1240,215,'Fetched directly by the browser',16,color='#566573')
box(60,260,1680,990,color=ink);icon('cloud',80,274,44);text(140,306,'AWS Cloud  /  Region: us-east-2',24,bold=True)
service('waf',120,350,'AWS WAF (REGIONAL)',['Common + Known Bad Inputs rules','Per-IP rate limit: 2,000 / 5 min'])
service('igw',605,350,'Internet gateway',['Public ingress / NAT egress'])
service('acm',1170,350,'AWS Certificate Manager',['Issued certificate for shop.lexyalonge.dev','DNS validation maintained at Dynadot'])
line([(330,215),(330,245),(635,245),(635,345)],ink);text(460,232,'HTTPS 443',17)
box(90,450,1100,740,color=purple,fill='#FCFAFF');text(112,485,'Amazon VPC  •  10.0.0.0/16*',23,purple,True)
box(115,510,510,625,color='#7D8B96',dash=True);box(655,510,510,625,color='#7D8B96',dash=True)
text(135,540,'Availability Zone us-east-2a',20,bold=True);text(675,540,'Availability Zone us-east-2b',20,bold=True)
box(135,555,470,250,color=green,fill='#F2FAF5');box(675,555,470,250,color=green,fill='#F2FAF5')
text(150,585,'Public subnet · 10.0.1.0/24*',17,green);text(690,585,'Public subnet · 10.0.2.0/24*',17,green)
box(405,610,470,95,color=purple);service('alb',425,625,'Application Load Balancer',['One ALB spanning both public subnets'])
line([(635,410),(635,600)],ink);text(650,500,'TLS termination',16)
line([(350,421),(350,650),(400,650)],'#B43F53',True);line([(1280,420),(1280,440),(925,440),(925,650),(880,650)],'#B43F53',True)
service('nat',170,725,'NAT gateway A',['Elastic IP · outbound only']);service('nat',735,725,'NAT gateway B',['Elastic IP · outbound only'])
box(135,855,470,255,color=blue,fill='#F1F7FC');box(675,855,470,255,color=blue,fill='#F1F7FC');text(150,883,'Private app subnet · 10.0.11.0/24*',17,blue);text(690,883,'Private app subnet · 10.0.12.0/24*',17,blue)
box(245,910,900,175,color=orange,dash=True);icon('asg',610,915,40);text(660,942,'EC2 Auto Scaling group',20,orange,True)
service('ec2',285,970,'EC2 / Apache',['Amazon Linux 2023 · t3.micro','Static storefront · no public IP']);service('ec2',765,970,'EC2 / Apache',['Amazon Linux 2023 · t3.micro','Static storefront · no public IP'])
line([(560,706),(560,830),(315,830),(315,960)],ink);line([(730,706),(730,830),(795,830),(795,960)],ink);text(390,822,'Target group: HTTP 80 · health check /',17)
line([(210,970),(210,790)],blue,True);line([(1110,970),(1110,790)],blue,True);text(141,846,'Outbound 80/443 via local NAT',15,blue);text(696,846,'Outbound 80/443 via local NAT',15,blue)
text(270,1165,'Min 2 · baseline 2 · max 3  |  CPU target 60%  |  warmup 300 s',19,orange)
box(1230,475,480,705,color='#9AA7B3',fill='#FAFBFC');text(1250,507,'Regional services & operations',23,bold=True)
service('s3',1250,535,'Amazon S3',['Private approved release object','SHA-256 verified bootstrap / restore'])
service('iam',1250,645,'AWS IAM',['EC2 instance profile','SSM + exact-object S3 read'])
service('ssm',1250,755,'AWS Systems Manager',['Run Command administration','Agent connections via NAT / HTTPS'])
service('cw',1250,865,'Amazon CloudWatch',['CPU target tracking; WAF metrics','Healthy targets + ALB / app 5xx alarms'])
service('sns',1250,1000,'Amazon SNS',['Operations topic → confirmed email','ALARM and OK notifications'])
line([(1300,940),(1300,990)],purple,True);text(1320,969,'Alarm actions',16,purple)
text(1250,1130,'Logical associations; services outside the VPC.',16,color='#566573');text(1250,1154,'S3 and SSM access uses NAT, not endpoints.',16,color='#566573')
line([(1148,1080),(1208,1080),(1208,578),(1240,578)],blue,True)
text(100,1220,'Security: ALB accepts 80/443; port 80 redirects to HTTPS. Web SG allows HTTP 80 only from the ALB SG.',18)
line([(65,1280),(120,1280)],ink);text(135,1286,'Request / forwarding path',17)
line([(465,1280),(520,1280)],blue,True);text(535,1286,'DNS / outbound / release access',17)
line([(950,1280),(1005,1280)],'#B43F53',True);text(1020,1286,'Service association (not a network hop)',17)
text(60,1324,'* CIDRs are Terraform defaults; not independently re-queried. Static demo: no RDS, CloudFront, Route 53 or payment backend.',17,color='#566573')
svg.append('</svg>');(ROOT/'retail-deployed-architecture.svg').write_text('\n'.join(svg));ET.indent(mx);ET.ElementTree(mx).write(ROOT/'retail-deployed-architecture.drawio',encoding='utf-8',xml_declaration=True)
print('Created self-contained SVG and editable drawio; official icons:',len(icons))
