* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2396 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n21 n16 vss vss ${nmos} ${width}
${prefix}2 n18 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n14 n21 vss ${nmos} ${width}
${prefix}4 n25 n14 n18 vss ${nmos} ${width}
${prefix}5 n24 vref1 n13 vss ${nmos} ${width}
${prefix}6 n20 n25 n13 vss ${nmos} ${width}
${prefix}7 n13 vb2 vss vss ${nmos} ${width}
${prefix}8 n16 vb3 n20 vdd ${pmos} ${mir}
${prefix}9 n25 vb3 n24 vdd ${pmos} ${mir}
${prefix}10 n24 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n25 n14 vss vss ${nmos} ${width}
${prefix}13 n14 n14 n25 vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n17 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vss vss ${nmos} ${width}
${prefix}19 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}20 vb5 n15 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n15 vdd vdd ${pmos} ${mir}
${prefix}22 vout2 n16 vout1 vdd ${pmos} ${mir}
${prefix}23 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}24 n19 n25 n22 vdd ${pmos} ${mir}
${prefix}25 n22 vb7 vin1 vdd ${pmos} ${mir}
${prefix}26 n16 n16 n23 vdd ${pmos} ${mir}
${prefix}27 n23 n25 vin1 vdd ${pmos} ${mir}
${prefix}28 vout2 n19 vss vss ${nmos} ${width}
${prefix}29 vout2 vb6 vss vss ${nmos} ${width}
${prefix}30 n19 n19 vss vss ${nmos} ${width}
${prefix}31 n16 vb6 vss vss ${nmos} ${width}
.ends sky_at_2396
