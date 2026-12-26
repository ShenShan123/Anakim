* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2499 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n21 vref1 n13 n17 ${pmos} ${mir}
${prefix}2 n22 n25 n13 n17 ${pmos} ${mir}
${prefix}3 n13 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n14 vb3 n19 vin1 ${pmos} ${mir}
${prefix}5 n27 vb3 n18 vin1 ${pmos} ${mir}
${prefix}6 n19 n14 vin1 vin1 ${pmos} ${mir}
${prefix}7 n18 n14 vin1 vin1 ${pmos} ${mir}
${prefix}8 n22 vb2 vss vss ${nmos} ${width}
${prefix}9 n21 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n10 n22 vss ${nmos} ${width}
${prefix}11 n27 n10 n21 vss ${nmos} ${width}
${prefix}12 n28 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n28 vss ${nmos} ${width}
${prefix}14 n10 n11 vin1 vin1 ${pmos} ${mir}
R15 vin1 n26 10k
R16 n11 vss 10k
${prefix}17 n11 n11 n26 vin1 ${pmos} ${mir}
${prefix}18 vout1 n24 vin1 vin1 ${pmos} ${mir}
${prefix}19 n24 n23 vin1 vin1 ${pmos} ${mir}
${prefix}20 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}21 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}22 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}24 n12 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}25 n24 n12 vss vss ${nmos} ${width}
${prefix}26 n23 n27 vss vss ${nmos} ${width}
${prefix}27 n19 vb5 vss vss ${nmos} ${width}
${prefix}28 n16 vb6 n19 vss ${nmos} ${width}
${prefix}29 n20 n15 n19 vss ${nmos} ${width}
${prefix}30 n15 n27 vss vss ${nmos} ${width}
${prefix}31 n12 n12 vss vss ${nmos} ${width}
${prefix}32 n12 n27 vss vss ${nmos} ${width}
C33 vout1 n25 1p
C34 vout1 n27 1p
C35 n27 n15 1p
R36 n25 vss 10k
R37 vout1 n25 10k
.ends sky_at_2499
