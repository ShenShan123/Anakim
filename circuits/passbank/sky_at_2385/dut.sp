* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2385 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n23 n19 vss vss ${nmos} ${width}
${prefix}2 n20 n19 vss vss ${nmos} ${width}
${prefix}3 n19 n17 n23 vss ${nmos} ${width}
${prefix}4 n27 n17 n20 vss ${nmos} ${width}
${prefix}5 n26 vref1 n15 vss ${nmos} ${width}
${prefix}6 n22 n27 n15 vss ${nmos} ${width}
${prefix}7 n15 n16 vss vss ${nmos} ${width}
${prefix}8 n19 vb2 n22 vdd ${pmos} ${mir}
${prefix}9 n27 vb2 n26 vdd ${pmos} ${mir}
${prefix}10 n26 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n22 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n17 n17 n16 vss ${nmos} ${width}
${prefix}13 n16 n16 vss vss ${nmos} ${width}
${prefix}14 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb3 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n18 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n18 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n18 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n18 vdd vdd ${pmos} ${mir}
${prefix}24 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}25 vout2 n19 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}27 n21 n27 n24 vdd ${pmos} ${mir}
${prefix}28 n24 vb5 vin1 vdd ${pmos} ${mir}
${prefix}29 n19 n19 n25 vdd ${pmos} ${mir}
${prefix}30 n25 n27 vin1 vdd ${pmos} ${mir}
${prefix}31 vout2 n21 vss vss ${nmos} ${width}
${prefix}32 vout2 vb4 vss vss ${nmos} ${width}
${prefix}33 n21 n21 vss vss ${nmos} ${width}
${prefix}34 n19 vb4 vss vss ${nmos} ${width}
.ends sky_at_2385
