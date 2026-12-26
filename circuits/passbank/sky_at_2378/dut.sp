* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2378 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n29 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n17 n29 n19 n24 ${pmos} ${mir}
${prefix}6 n21 vref1 n19 n24 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n17 vss vss ${nmos} ${width}
${prefix}9 n27 n21 vss vss ${nmos} ${width}
${prefix}10 n28 n17 vss vss ${nmos} ${width}
${prefix}11 n23 n21 vss vss ${nmos} ${width}
${prefix}12 n29 n15 n26 vss ${nmos} ${width}
${prefix}13 n12 n15 n27 vss ${nmos} ${width}
${prefix}14 n17 n15 n28 vss ${nmos} ${width}
${prefix}15 n21 n15 n23 vss ${nmos} ${width}
${prefix}16 n29 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n29 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n16 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n20 vss vss ${nmos} ${width}
${prefix}22 n20 n20 vss vss ${nmos} ${width}
${prefix}23 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n16 vdd vdd ${pmos} ${mir}
${prefix}25 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}26 vout2 n18 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}28 n22 n29 n25 vdd ${pmos} ${mir}
${prefix}29 n25 vb6 vin1 vdd ${pmos} ${mir}
${prefix}30 n18 n18 n26 vdd ${pmos} ${mir}
${prefix}31 n26 n29 vin1 vdd ${pmos} ${mir}
${prefix}32 vout2 n22 vss vss ${nmos} ${width}
${prefix}33 vout2 vb5 vss vss ${nmos} ${width}
${prefix}34 n22 n22 vss vss ${nmos} ${width}
${prefix}35 n18 vb5 vss vss ${nmos} ${width}
.ends sky_at_2378
