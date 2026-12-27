* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_cva ip im op om vdd vss
Vb bias vss 'vd*0.78'
${prefix}an4 anet3 bias vss vss ${nmos} ${width} M=1
${prefix}an3 anet2 im anet3 vss ${nmos} ${width} M=1
${prefix}an2 om bias anet2 vss ${nmos} ${width} M=1
${prefix}an1 op bias anet1 vss ${nmos} ${width} M=1
${prefix}an0 anet1 ip anet3 vss ${nmos} ${width} M=1
Ra1 vdd om 10k
Ra0 vdd op 10k
Ca1 om vss 1p
Ca0 op vss 1p
.ends ai_cva
