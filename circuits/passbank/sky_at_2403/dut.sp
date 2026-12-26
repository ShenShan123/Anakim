* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2403 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n23 n25 n18 n20 ${pmos} ${mir}
${prefix}2 n24 vref1 n18 n20 ${pmos} ${mir}
${prefix}3 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n19 vb2 n22 vdd ${pmos} ${mir}
${prefix}5 n25 vb2 n21 vdd ${pmos} ${mir}
${prefix}6 n22 n19 vdd vdd ${pmos} ${mir}
${prefix}7 n21 n19 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n15 vss vss ${nmos} ${width}
${prefix}9 n23 n15 vss vss ${nmos} ${width}
${prefix}10 n19 n16 n24 vss ${nmos} ${width}
${prefix}11 n25 n16 n23 vss ${nmos} ${width}
${prefix}12 n16 n16 n15 vss ${nmos} ${width}
${prefix}13 n15 n15 vss vss ${nmos} ${width}
${prefix}14 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n13 vb3 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n17 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n17 vdd vdd ${pmos} ${mir}
${prefix}22 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n17 vdd vdd ${pmos} ${mir}
${prefix}24 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}25 vout2 n18 vout1 vdd ${pmos} ${mir}
${prefix}26 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}27 n22 n25 n23 vdd ${pmos} ${mir}
${prefix}28 n23 vb5 vin1 vdd ${pmos} ${mir}
${prefix}29 n18 n18 n24 vdd ${pmos} ${mir}
${prefix}30 n24 n25 vin1 vdd ${pmos} ${mir}
${prefix}31 vout2 n22 vss vss ${nmos} ${width}
${prefix}32 vout2 vb4 vss vss ${nmos} ${width}
${prefix}33 n22 n22 vss vss ${nmos} ${width}
${prefix}34 n18 vb4 vss vss ${nmos} ${width}
.ends sky_at_2403
