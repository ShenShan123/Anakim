* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2421 vb1 vb2 vb3 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n22 n22 vss vss ${nmos} ${width}
${prefix}2 n22 n22 vss vss ${nmos} ${width}
${prefix}3 n18 vref1 n17 vss ${nmos} ${width}
${prefix}4 n15 n22 n17 vss ${nmos} ${width}
${prefix}5 n17 n13 vss vss ${nmos} ${width}
${prefix}6 n22 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n11 vb1 vss ${nmos} ${width}
${prefix}13 n12 n9 n10 vss ${nmos} ${width}
${prefix}14 n11 n11 n10 vss ${nmos} ${width}
${prefix}15 n9 n9 n12 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n14 n12 vss vss ${nmos} ${width}
${prefix}18 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb1 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vout2 n16 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}24 n19 n22 n20 vdd ${pmos} ${mir}
${prefix}25 n20 vb2 vin1 vdd ${pmos} ${mir}
${prefix}26 n16 n16 n21 vdd ${pmos} ${mir}
${prefix}27 n21 n22 vin1 vdd ${pmos} ${mir}
${prefix}28 vout2 n19 vss vss ${nmos} ${width}
${prefix}29 vout2 vb3 vss vss ${nmos} ${width}
${prefix}30 n19 n19 vss vss ${nmos} ${width}
${prefix}31 n16 vb3 vss vss ${nmos} ${width}
.ends sky_at_2421
