* Analog Circuits SKY130, analogtobi_1093. See docs/source-audit.md.
.subckt port_at_1093 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vclk2 n13 vdd ${nmos} ${width}
${prefix}4 vout2 vclk1 n14 vdd ${nmos} ${width}
${prefix}5 vout1 vclk1 n13 vdd ${nmos} ${width}
${prefix}6 vout1 vclk2 n14 vdd ${nmos} ${width}
${prefix}7 n14 vin2 vss vss ${nmos} ${width}
${prefix}8 n13 vin1 vss vss ${nmos} ${width}
C9 vout1 vout2 1p
C10 n11 vin2 1p
C11 n12 vin1 1p
R12 vb3 vclk2 10k
R13 vclk1 vb3 10k
R14 vout1 vdd 10k
R15 vdd vout2 10k
R16 vb2 vin2 10k
R17 vin1 vb2 10k
R18 vb1 n11 10k
R19 n12 vb1 10k
.ends port_at_1093
