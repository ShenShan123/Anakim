* Analog Circuits SKY130, analogtobi_1098. See docs/source-audit.md.
.subckt port_at_1098 vb1 vb2 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n14 n12 n13 vdd ${pmos} ${mir}
${prefix}2 n12 n14 n13 vdd ${pmos} ${mir}
${prefix}3 n13 vb2 vdd vdd ${pmos} ${mir}
R4 vb1 n10 10k
R5 n11 vb1 10k
R6 vdd vout2 10k
R7 vdd vout1 10k
${prefix}8 n14 n10 vss vss ${nmos} ${width}
${prefix}9 n12 n11 vss vss ${nmos} ${width}
${prefix}10 vout2 vclk1 n14 vss ${nmos} ${width}
${prefix}11 vout1 vclk2 n14 vss ${nmos} ${width}
${prefix}12 vout2 vclk2 n12 vss ${nmos} ${width}
${prefix}13 vout1 vclk1 n12 vss ${nmos} ${width}
C14 n10 vin2 1p
C15 n11 vin1 1p
.ends port_at_1098
