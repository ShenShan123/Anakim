* Analog Circuits SKY130, analogtobi_1092. See docs/source-audit.md.
.subckt port_at_1092 ib1 vb1 vb2 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n12 vin2 ib1 vss ${nmos} ${width}
${prefix}2 n11 vin1 ib1 vss ${nmos} ${mir}
${prefix}3 vout1 vclk2 n12 vss ${nmos} ${mir}
${prefix}4 vout2 vclk1 n12 vss ${nmos} ${mir}
${prefix}5 vout2 vclk2 n11 vss ${nmos} ${mir}
${prefix}6 vout1 vclk1 n11 vss ${nmos} ${mir}
R7 vb1 vclk2 10k
R8 vclk1 vb1 10k
R9 vb2 vin2 10k
R10 vin1 vb2 10k
R11 vdd vout2 10k
R12 vdd vout1 10k
.ends port_at_1092
