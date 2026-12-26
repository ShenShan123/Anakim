* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1045 ib1 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n10 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n9 vdd ${pmos} ${mir}
${prefix}4 n11 vin1 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}11 n9 ib1 vdd vdd ${pmos} ${mir}
${prefix}12 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}13 n15 n10 vss vss ${nmos} ${width}
${prefix}14 n14 n12 vss vss ${nmos} ${width}
${prefix}15 n11 n13 vss vss ${nmos} ${width}
${prefix}16 n13 n11 vss vss ${nmos} ${width}
${prefix}17 n13 vclk2 n11 vss ${nmos} ${width}
${prefix}18 vout2 vout1 n15 vss ${nmos} ${width}
${prefix}19 vout1 vout2 n14 vss ${nmos} ${width}
${prefix}20 n12 vclk1 n11 vss ${nmos} ${width}
${prefix}21 n10 vclk1 n13 vss ${nmos} ${width}
.ends sky_at_1045
