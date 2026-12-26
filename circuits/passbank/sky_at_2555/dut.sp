* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2555 vb1 vb2 vb3 vb4 vb5 vb6 vdd vout1 vref1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 n27 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n20 n17 n23 ${pmos} ${mir}
${prefix}6 n19 vref1 n17 n23 ${pmos} ${mir}
${prefix}7 n17 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n24 n15 vss vss ${nmos} ${width}
${prefix}9 n25 n19 vss vss ${nmos} ${width}
${prefix}10 n26 n15 vss vss ${nmos} ${width}
${prefix}11 n22 n19 vss vss ${nmos} ${width}
${prefix}12 n27 n13 n24 vss ${nmos} ${width}
${prefix}13 n10 n13 n25 vss ${nmos} ${width}
${prefix}14 n15 n13 n26 vss ${nmos} ${width}
${prefix}15 n19 n13 n22 vss ${nmos} ${width}
${prefix}16 n28 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n28 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n14 vdd vdd ${pmos} ${mir}
R21 n18 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n14 vb3 n18 vss ${nmos} ${width}
${prefix}24 n21 n27 vout1 vdd ${pmos} ${mir}
${prefix}25 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}26 n16 vb4 vdd vdd ${pmos} ${mir}
${prefix}27 n21 vb6 vss vss ${nmos} ${width}
${prefix}28 n16 vb5 n21 vss ${nmos} ${width}
R29 n20 vss 10k
R30 vout1 n20 10k
C31 n27 vss 1p
C32 n16 vout1 1p
.ends sky_at_2555
