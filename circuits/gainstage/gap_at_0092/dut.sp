* Analog Circuits SKY130, analogtobi_0092. See docs/source-audit.md.
.subckt gap_at_0092 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 vin2 n9 vss ${nmos} ${width}
${prefix}2 n8 vin1 n9 vss ${nmos} ${width}
${prefix}3 n9 vb1 vss vss ${nmos} ${width}
${prefix}4 vout2 vb2 n10 vss ${nmos} ${width}
${prefix}5 vout1 vb2 n8 vss ${nmos} ${width}
${prefix}6 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 vout1 vdd vdd ${pmos} ${mir}
R8 n10 n8 10k
.ends gap_at_0092
