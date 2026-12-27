* Analog Circuits SKY130, analogtobi_1037. See docs/source-audit.md.
.subckt gap_at_1037 vclk1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n7 vin2 vss vss ${nmos} ${width}
${prefix}2 n10 vin1 vss vss ${nmos} ${width}
${prefix}3 n8 vout2 n7 vss ${nmos} ${width}
${prefix}4 n9 vout1 n10 vss ${nmos} ${width}
${prefix}5 vout1 vclk1 n8 vss ${nmos} ${width}
${prefix}6 vout2 vclk1 n9 vss ${nmos} ${width}
${prefix}7 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}10 vout2 vout1 vdd vdd ${pmos} ${mir}
.ends gap_at_1037
