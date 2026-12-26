* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0986 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vss
${prefix}1 n17 n21 n20 vdd ${pmos} ${mir}
${prefix}2 n23 n22 n11 vdd ${pmos} ${mir}
${prefix}3 vss n19 n20 vdd ${pmos} ${mir}
${prefix}4 vss n12 n11 vdd ${pmos} ${mir}
${prefix}5 n22 vin1 n9 vdd ${pmos} ${mir}
${prefix}6 n21 vin2 n9 vdd ${pmos} ${mir}
${prefix}7 n10 n26 n25 vdd ${pmos} ${mir}
${prefix}8 vout1 n26 n24 vdd ${pmos} ${mir}
${prefix}9 n24 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n25 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n26 vb2 n14 vdd ${pmos} ${mir}
${prefix}12 vss vb2 n15 vdd ${pmos} ${mir}
${prefix}13 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}19 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}20 n21 vb4 vss vss ${nmos} ${width}
${prefix}21 n19 vb4 vss vss ${nmos} ${width}
${prefix}22 n17 vb4 vss vss ${nmos} ${width}
${prefix}23 n16 vb4 vss vss ${nmos} ${width}
${prefix}24 n26 vb4 vss vss ${nmos} ${width}
${prefix}25 n23 vb4 vss vss ${nmos} ${width}
${prefix}26 n12 vb4 vss vss ${nmos} ${width}
${prefix}27 n22 vb4 vss vss ${nmos} ${width}
${prefix}28 vdd vb3 n19 vss ${nmos} ${width}
${prefix}29 n18 vb3 n17 vss ${nmos} ${width}
${prefix}30 vdd vb3 n12 vss ${nmos} ${width}
${prefix}31 n13 vb3 n23 vss ${nmos} ${width}
${prefix}32 n10 n13 n22 vss ${nmos} ${width}
${prefix}33 vout1 n18 n21 vss ${nmos} ${width}
${prefix}34 n14 n24 n16 vss ${nmos} ${width}
${prefix}35 vdd n15 n16 vss ${nmos} ${width}
.ends sky_at_0986
