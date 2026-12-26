* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2414 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n21 n23 n15 n18 ${pmos} ${mir}
${prefix}2 n22 vref1 n15 n18 ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n17 vb3 n20 vdd ${pmos} ${mir}
${prefix}5 n23 vb3 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n22 vb2 vss vss ${nmos} ${width}
${prefix}9 n21 vb2 vss vss ${nmos} ${width}
${prefix}10 n17 n13 n22 vss ${nmos} ${width}
${prefix}11 n23 n13 n21 vss ${nmos} ${width}
${prefix}12 n23 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n23 vss ${nmos} ${width}
${prefix}14 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n16 vss vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n14 vdd vdd ${pmos} ${mir}
${prefix}21 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vout2 n15 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}24 n20 n23 n21 vdd ${pmos} ${mir}
${prefix}25 n21 vb7 vin1 vdd ${pmos} ${mir}
${prefix}26 n15 n15 n22 vdd ${pmos} ${mir}
${prefix}27 n22 n23 vin1 vdd ${pmos} ${mir}
${prefix}28 vout2 n20 vss vss ${nmos} ${width}
${prefix}29 vout2 vb6 vss vss ${nmos} ${width}
${prefix}30 n20 n20 vss vss ${nmos} ${width}
${prefix}31 n15 vb6 vss vss ${nmos} ${width}
.ends sky_at_2414
