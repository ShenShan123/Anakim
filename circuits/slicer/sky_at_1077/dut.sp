* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1077 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 vout1 vout2 vss vss ${nmos} ${width}
${prefix}3 vout2 vout1 vss vss ${nmos} ${width}
${prefix}4 vout2 n15 vss vss ${nmos} ${width}
${prefix}5 n12 vin1 n13 vss ${nmos} ${width}
${prefix}6 n15 vin2 n14 vss ${nmos} ${width}
${prefix}7 n13 n15 n8 vss ${nmos} ${width}
${prefix}8 n14 n12 n8 vss ${nmos} ${width}
${prefix}9 n8 vclk1 vss vss ${nmos} ${width}
${prefix}10 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}11 n15 vclk1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vclk2 n10 vdd ${pmos} ${mir}
${prefix}13 n15 vclk2 n11 vdd ${pmos} ${mir}
${prefix}14 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}15 vout1 vout2 n9 vdd ${pmos} ${mir}
${prefix}16 vout2 vout1 n9 vdd ${pmos} ${mir}
${prefix}17 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}20 n11 n12 vdd vdd ${pmos} ${mir}
.ends sky_at_1077
