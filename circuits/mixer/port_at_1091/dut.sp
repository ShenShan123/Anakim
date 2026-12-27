* Analog Circuits SKY130, analogtobi_1091. See docs/source-audit.md.
.subckt port_at_1091 ib1 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 ib1 vdd vdd ${pmos} ${mir}
C5 vout2 vss 1p
C6 vout1 vss 1p
${prefix}7 n10 vclk2 vss vss ${nmos} ${width}
${prefix}8 n9 vclk1 vss vss ${nmos} ${width}
${prefix}9 vout2 vin1 n10 vss ${nmos} ${width}
${prefix}10 vout1 vin2 n10 vss ${nmos} ${width}
${prefix}11 vout2 vin2 n9 vss ${nmos} ${width}
${prefix}12 vout1 vin1 n9 vss ${nmos} ${width}
R13 ib1 vout2 10k
R14 ib1 vout1 10k
.ends port_at_1091
