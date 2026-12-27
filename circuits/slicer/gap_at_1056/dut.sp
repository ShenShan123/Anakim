* Analog Circuits SKY130, analogtobi_1056. See docs/source-audit.md.
.subckt gap_at_1056 ib1 vclk1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vclk1 vout2 vdd ${pmos} ${mir}
${prefix}2 n9 vclk1 vout1 vdd ${pmos} ${mir}
${prefix}3 n10 vclk1 vout2 vdd ${pmos} ${mir}
${prefix}4 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vin1 n9 vss ${nmos} ${width}
${prefix}7 n10 vin2 n10 vss ${nmos} ${width}
${prefix}8 n10 vin1 ib1 vss ${nmos} ${width}
${prefix}9 n9 vin2 ib1 vss ${nmos} ${width}
${prefix}10 n8 vclk1 vss vss ${nmos} ${width}
${prefix}11 vout2 vout1 n8 vss ${nmos} ${width}
${prefix}12 vout1 vout2 n8 vss ${nmos} ${width}
${prefix}13 vdd vclk1 n9 vss ${nmos} ${width}
${prefix}14 vdd vclk1 n10 vss ${nmos} ${width}
.ends gap_at_1056
