* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2438 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n20 n20 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n13 n20 n15 vss ${nmos} ${width}
${prefix}5 n15 n11 vss vss ${nmos} ${width}
${prefix}6 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n21 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n21 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n12 vss vss ${nmos} ${width}
${prefix}17 n10 n12 vss vss ${nmos} ${width}
${prefix}18 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 n12 vb2 vdd vdd ${pmos} ${mir}
R20 n12 n10 10k
${prefix}21 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}23 n17 n20 n18 vdd ${pmos} ${mir}
${prefix}24 n18 vb4 vin1 vdd ${pmos} ${mir}
${prefix}25 n14 n14 n19 vdd ${pmos} ${mir}
${prefix}26 n19 n20 vin1 vdd ${pmos} ${mir}
${prefix}27 vout2 n17 vss vss ${nmos} ${width}
${prefix}28 vout2 vb3 vss vss ${nmos} ${width}
${prefix}29 n17 n17 vss vss ${nmos} ${width}
${prefix}30 n14 vb3 vss vss ${nmos} ${width}
.ends sky_at_2438
