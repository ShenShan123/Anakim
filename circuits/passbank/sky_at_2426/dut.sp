* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2426 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n19 n19 vss vss ${nmos} ${width}
${prefix}3 n15 vref1 n14 vss ${nmos} ${width}
${prefix}4 n12 n19 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n11 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 vout2 n13 vout1 vdd ${pmos} ${mir}
${prefix}19 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}20 n16 n19 n17 vdd ${pmos} ${mir}
${prefix}21 n17 vb4 vin1 vdd ${pmos} ${mir}
${prefix}22 n13 n13 n18 vdd ${pmos} ${mir}
${prefix}23 n18 n19 vin1 vdd ${pmos} ${mir}
${prefix}24 vout2 n16 vss vss ${nmos} ${width}
${prefix}25 vout2 vb3 vss vss ${nmos} ${width}
${prefix}26 n16 n16 vss vss ${nmos} ${width}
${prefix}27 n13 vb3 vss vss ${nmos} ${width}
.ends sky_at_2426
