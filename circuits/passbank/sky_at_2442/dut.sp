* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2442 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n23 n23 vss vss ${nmos} ${width}
${prefix}2 n23 n23 vss vss ${nmos} ${width}
${prefix}3 n19 vref1 n18 vss ${nmos} ${width}
${prefix}4 n16 n23 n18 vss ${nmos} ${width}
${prefix}5 n18 n14 vss vss ${nmos} ${width}
${prefix}6 n23 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}9 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 n24 n15 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n24 vdd vdd ${pmos} ${mir}
${prefix}15 n24 n24 vdd vdd ${pmos} ${mir}
${prefix}16 n11 n12 n15 vss ${nmos} ${width}
${prefix}17 n13 n10 n11 vss ${nmos} ${width}
${prefix}18 n12 n12 n11 vss ${nmos} ${width}
${prefix}19 n10 n10 n13 vss ${nmos} ${width}
${prefix}20 n15 n15 vss vss ${nmos} ${width}
${prefix}21 vb2 n13 vss vss ${nmos} ${width}
${prefix}22 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}25 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}26 vout2 n17 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}28 n20 n23 n21 vdd ${pmos} ${mir}
${prefix}29 n21 vb4 vin1 vdd ${pmos} ${mir}
${prefix}30 n17 n17 n22 vdd ${pmos} ${mir}
${prefix}31 n22 n23 vin1 vdd ${pmos} ${mir}
${prefix}32 vout2 n20 vss vss ${nmos} ${width}
${prefix}33 vout2 vb3 vss vss ${nmos} ${width}
${prefix}34 n20 n20 vss vss ${nmos} ${width}
${prefix}35 n17 vb3 vss vss ${nmos} ${width}
.ends sky_at_2442
