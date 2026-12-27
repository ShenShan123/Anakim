* Analog Circuits SKY130, analogtobi_0084. See docs/source-audit.md.
.subckt gap_at_0084 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 n10 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}3 n10 vb1 vss vss ${nmos} ${width}
${prefix}4 vout2 vb2 n8 n8 ${pmos} ${mir}
${prefix}5 vout1 vb2 n9 n9 ${pmos} ${mir}
R6 vdd n8 10k
R7 vdd n9 10k
.ends gap_at_0084
