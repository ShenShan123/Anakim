* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2443 vb1 vb2 vb3 vb4 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n21 n21 vss vss ${nmos} ${width}
${prefix}3 n17 vref1 n16 vss ${nmos} ${width}
${prefix}4 n13 n21 n16 vss ${nmos} ${width}
${prefix}5 n16 n11 vss vss ${nmos} ${width}
${prefix}6 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n11 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vss vss ${nmos} ${width}
${prefix}12 n22 n12 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n22 vdd vdd ${pmos} ${mir}
${prefix}15 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n15 n10 vss vss ${nmos} ${width}
${prefix}18 vb2 n12 n15 vss ${nmos} ${width}
${prefix}19 n12 n12 vss vss ${nmos} ${width}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n12 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vout2 n14 vout1 vdd ${pmos} ${mir}
${prefix}24 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}25 n18 n21 n19 vdd ${pmos} ${mir}
${prefix}26 n19 vb4 vin1 vdd ${pmos} ${mir}
${prefix}27 n14 n14 n20 vdd ${pmos} ${mir}
${prefix}28 n20 n21 vin1 vdd ${pmos} ${mir}
${prefix}29 vout2 n18 vss vss ${nmos} ${width}
${prefix}30 vout2 vb3 vss vss ${nmos} ${width}
${prefix}31 n18 n18 vss vss ${nmos} ${width}
${prefix}32 n14 vb3 vss vss ${nmos} ${width}
.ends sky_at_2443
