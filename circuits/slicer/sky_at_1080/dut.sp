* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1080 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n15 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n14 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 n12 vin2 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vin1 n10 vdd ${pmos} ${mir}
${prefix}5 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}6 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}7 n17 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vclk1 vdd vdd ${pmos} ${mir}
${prefix}9 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}10 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}11 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}12 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vclk1 vdd vdd ${pmos} ${mir}
${prefix}16 n20 n12 vss vss ${nmos} ${width}
${prefix}17 vout2 n14 n20 vss ${nmos} ${width}
${prefix}18 n21 n8 vss vss ${nmos} ${width}
${prefix}19 vout1 n15 n21 vss ${nmos} ${width}
${prefix}20 n15 n12 vss vss ${nmos} ${width}
${prefix}21 n14 n8 vss vss ${nmos} ${width}
${prefix}22 n12 vclk2 vss vss ${nmos} ${width}
${prefix}23 n8 vclk2 vss vss ${nmos} ${width}
${prefix}24 n17 n18 vss vss ${nmos} ${width}
${prefix}25 n19 n16 vss vss ${nmos} ${width}
${prefix}26 vout2 vout1 n17 vss ${nmos} ${width}
${prefix}27 vout1 vout2 n19 vss ${nmos} ${width}
${prefix}28 n16 vclk2 vss vss ${nmos} ${width}
${prefix}29 n18 vclk2 vss vss ${nmos} ${width}
${prefix}30 n11 vclk1 vss vss ${nmos} ${width}
${prefix}31 n9 vin1 n11 vss ${nmos} ${width}
${prefix}32 n13 vin2 n11 vss ${nmos} ${width}
.ends sky_at_1080
