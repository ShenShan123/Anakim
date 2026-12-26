* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2377 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n29 vb1 n14 vdd ${pmos} ${mir}
${prefix}4 n11 vb1 n13 vdd ${pmos} ${mir}
${prefix}5 n17 n29 n19 n24 ${pmos} ${mir}
${prefix}6 n21 vref1 n19 n24 ${pmos} ${mir}
${prefix}7 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n17 vss vss ${nmos} ${width}
${prefix}9 n27 n21 vss vss ${nmos} ${width}
${prefix}10 n28 n17 vss vss ${nmos} ${width}
${prefix}11 n23 n21 vss vss ${nmos} ${width}
${prefix}12 n29 n15 n26 vss ${nmos} ${width}
${prefix}13 n11 n15 n27 vss ${nmos} ${width}
${prefix}14 n17 n15 n28 vss ${nmos} ${width}
${prefix}15 n21 n15 n23 vss ${nmos} ${width}
${prefix}16 n29 n15 vss vss ${nmos} ${width}
${prefix}17 n15 n15 n29 vss ${nmos} ${width}
${prefix}18 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}19 n12 n12 vss vss ${nmos} ${width}
${prefix}20 n20 n12 vss vss ${nmos} ${width}
${prefix}21 n16 vb3 n20 vss ${nmos} ${width}
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}26 vout2 n18 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}28 n22 n29 n25 vdd ${pmos} ${mir}
${prefix}29 n25 vb5 vin1 vdd ${pmos} ${mir}
${prefix}30 n18 n18 n26 vdd ${pmos} ${mir}
${prefix}31 n26 n29 vin1 vdd ${pmos} ${mir}
${prefix}32 vout2 n22 vss vss ${nmos} ${width}
${prefix}33 vout2 vb4 vss vss ${nmos} ${width}
${prefix}34 n22 n22 vss vss ${nmos} ${width}
${prefix}35 n18 vb4 vss vss ${nmos} ${width}
.ends sky_at_2377
