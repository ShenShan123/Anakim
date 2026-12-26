* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2432 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n21 n21 vss vss ${nmos} ${width}
${prefix}3 n17 vref1 n16 vss ${nmos} ${width}
${prefix}4 n13 n21 n16 vss ${nmos} ${width}
${prefix}5 n16 n11 vss vss ${nmos} ${width}
${prefix}6 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 vb1 n12 vss vss ${nmos} ${width}
${prefix}12 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n15 n10 vss vss ${nmos} ${width}
${prefix}16 vb2 n12 n15 vss ${nmos} ${width}
${prefix}17 n12 n12 vss vss ${nmos} ${width}
${prefix}18 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}22 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}23 n18 n21 n19 vdd ${pmos} ${mir}
${prefix}24 n19 vb4 vin1 vdd ${pmos} ${mir}
${prefix}25 n14 n14 n20 vdd ${pmos} ${mir}
${prefix}26 n20 n21 vin1 vdd ${pmos} ${mir}
${prefix}27 vout2 n18 vss vss ${nmos} ${width}
${prefix}28 vout2 vb3 vss vss ${nmos} ${width}
${prefix}29 n18 n18 vss vss ${nmos} ${width}
${prefix}30 n14 vb3 vss vss ${nmos} ${width}
.ends sky_at_2432
