* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2481 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n20 n14 vss vss ${nmos} ${width}
${prefix}2 n17 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n20 vss ${nmos} ${width}
${prefix}4 n26 n11 n17 vss ${nmos} ${width}
${prefix}5 n21 n24 n10 vss ${nmos} ${width}
${prefix}6 n19 vref1 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n19 vin1 ${pmos} ${mir}
${prefix}9 n26 vb3 n21 vin1 ${pmos} ${mir}
${prefix}10 n21 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n19 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n27 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n27 vss ${nmos} ${width}
${prefix}14 n11 n12 vin1 vin1 ${pmos} ${mir}
R15 vin1 n25 10k
R16 n12 vss 10k
${prefix}17 n12 n12 n25 vin1 ${pmos} ${mir}
${prefix}18 vout1 n23 vin1 vin1 ${pmos} ${mir}
${prefix}19 n23 n22 vin1 vin1 ${pmos} ${mir}
${prefix}20 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}21 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}22 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}24 n13 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}25 n23 n13 vss vss ${nmos} ${width}
${prefix}26 n22 n26 vss vss ${nmos} ${width}
${prefix}27 n18 vb5 vss vss ${nmos} ${width}
${prefix}28 n16 vb6 n18 vss ${nmos} ${width}
${prefix}29 n19 n15 n18 vss ${nmos} ${width}
${prefix}30 n15 n26 vss vss ${nmos} ${width}
${prefix}31 n13 n13 vss vss ${nmos} ${width}
${prefix}32 n13 n26 vss vss ${nmos} ${width}
C33 vout1 n24 1p
C34 vout1 n26 1p
C35 n26 n15 1p
R36 n24 vss 10k
R37 vout1 n24 10k
.ends sky_at_2481
