* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_tsva ip im op om vdd vss
Vb1 avb1 vss 'vd*(0.78)'
Vb2 avb2 vss 'vd*(0.28)'
Vb3 avb3 vss 'vd*(1-vb)'
Vb4 avb4 vss 'vd*(vb)'
Vb5 avb5 vss 'vd*(vb)'
${prefix}an6 om avb5 vss vss ${nmos} ${width} M=1
${prefix}an5 op avb5 vss vss ${nmos} ${width} M=1
${prefix}an4 anet7 avb4 vss vss ${nmos} ${width} M=1
${prefix}an3 anet6 im anet7 vss ${nmos} ${width} M=1
${prefix}an2 anet5 ip anet7 vss ${nmos} ${width} M=1
${prefix}an1 anet9 avb1 anet6 vss ${nmos} ${width} M=1
${prefix}an0 anet8 avb1 anet5 vss ${nmos} ${width} M=1
${prefix}ap5 op anet8 vdd vdd ${pmos} ${width} M=1
${prefix}ap4 om anet9 vdd vdd ${pmos} ${width} M=1
${prefix}ap3 anet9 avb2 anet2 vdd ${pmos} ${width} M=1
${prefix}ap2 anet8 avb2 anet1 vdd ${pmos} ${width} M=1
${prefix}ap1 anet2 avb3 vdd vdd ${pmos} ${width} M=1
${prefix}ap0 anet1 avb3 vdd vdd ${pmos} ${width} M=1
Ca3 om vss 1p
Ca2 op vss 1p
Ca1 anet9 om 200f
Ca0 anet8 op 200f
.ends ai_tsva
