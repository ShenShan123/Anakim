* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1005 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vb9 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n26 vb5 n23 vdd ${pmos} ${mir}
${prefix}2 n28 vb5 n18 vdd ${pmos} ${mir}
${prefix}3 n23 vb4 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb4 vdd vdd ${pmos} ${mir}
${prefix}5 n29 vb2 n25 vdd ${pmos} ${mir}
${prefix}6 n17 vb2 n19 vdd ${pmos} ${mir}
${prefix}7 n25 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n29 n31 vdd ${pmos} ${mir}
${prefix}10 vout2 n17 n16 vdd ${pmos} ${mir}
${prefix}11 n31 vb9 vdd vdd ${pmos} ${mir}
${prefix}12 n16 vb9 vdd vdd ${pmos} ${mir}
${prefix}13 n27 vin1 n15 vdd ${pmos} ${mir}
${prefix}14 n30 vin2 n15 vdd ${pmos} ${mir}
${prefix}15 n15 vb7 vdd vdd ${pmos} ${mir}
${prefix}16 n26 vb6 vss vss ${nmos} ${width}
${prefix}17 n22 vb6 vss vss ${nmos} ${width}
${prefix}18 n20 vb6 vss vss ${nmos} ${width}
${prefix}19 n28 vb6 vss vss ${nmos} ${width}
${prefix}20 n23 n30 n22 vss ${nmos} ${width}
${prefix}21 n18 vss n22 vss ${nmos} ${width}
${prefix}22 n23 vss n20 vss ${nmos} ${width}
${prefix}23 n18 n27 n20 vss ${nmos} ${width}
${prefix}24 n29 vb3 vss vss ${nmos} ${width}
${prefix}25 n24 vb3 vss vss ${nmos} ${width}
${prefix}26 n21 vb3 vss vss ${nmos} ${width}
${prefix}27 n17 vb3 vss vss ${nmos} ${width}
${prefix}28 n25 n31 n24 vss ${nmos} ${width}
${prefix}29 n19 vss n24 vss ${nmos} ${width}
${prefix}30 n25 vss n21 vss ${nmos} ${width}
${prefix}31 n19 n16 n21 vss ${nmos} ${width}
${prefix}32 n27 vb8 vss vss ${nmos} ${width}
${prefix}33 n30 vb8 vss vss ${nmos} ${width}
${prefix}34 vout1 n26 n30 vss ${nmos} ${width}
${prefix}35 vout2 n28 n27 vss ${nmos} ${width}
.ends sky_at_1005
