* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2369 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vout2 vref1 vss
${prefix}1 n15 vb1 n27 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n26 vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n25 vdd ${pmos} ${mir}
${prefix}4 n28 vb1 n24 vdd ${pmos} ${mir}
${prefix}5 n27 n15 vdd vdd ${pmos} ${mir}
${prefix}6 n26 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n25 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n13 n23 vss ${nmos} ${width}
${prefix}10 n28 n13 n22 vss ${nmos} ${width}
${prefix}11 n18 vref1 n17 vss ${nmos} ${width}
${prefix}12 n15 n28 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n12 vss vss ${nmos} ${width}
${prefix}15 n22 n12 vss vss ${nmos} ${width}
${prefix}16 n28 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n28 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n16 vss vss ${nmos} ${width}
${prefix}22 n16 n16 vss vss ${nmos} ${width}
${prefix}23 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}24 vb4 n14 vdd vdd ${pmos} ${mir}
${prefix}25 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}26 vout2 n15 vout1 vdd ${pmos} ${mir}
${prefix}27 vout1 vout2 vin1 vdd ${pmos} ${mir}
${prefix}28 n19 n28 n20 vdd ${pmos} ${mir}
${prefix}29 n20 vb6 vin1 vdd ${pmos} ${mir}
${prefix}30 n15 n15 n21 vdd ${pmos} ${mir}
${prefix}31 n21 n28 vin1 vdd ${pmos} ${mir}
${prefix}32 vout2 n19 vss vss ${nmos} ${width}
${prefix}33 vout2 vb5 vss vss ${nmos} ${width}
${prefix}34 n19 n19 vss vss ${nmos} ${width}
${prefix}35 n15 vb5 vss vss ${nmos} ${width}
.ends sky_at_2369
