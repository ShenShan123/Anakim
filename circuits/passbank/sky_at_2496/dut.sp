* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2496 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n22 vref1 n14 n18 ${pmos} ${mir}
${prefix}2 n23 n26 n14 n18 ${pmos} ${mir}
${prefix}3 n14 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n15 vb3 n20 vin1 ${pmos} ${mir}
${prefix}5 n27 vb3 n19 vin1 ${pmos} ${mir}
${prefix}6 n20 n15 vin1 vin1 ${pmos} ${mir}
${prefix}7 n19 n15 vin1 vin1 ${pmos} ${mir}
${prefix}8 n23 vb2 vss vss ${nmos} ${width}
${prefix}9 n22 vb2 vss vss ${nmos} ${width}
${prefix}10 n15 n11 n23 vss ${nmos} ${width}
${prefix}11 n27 n11 n22 vss ${nmos} ${width}
${prefix}12 n28 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n28 vss ${nmos} ${width}
${prefix}14 n11 n12 vin1 vin1 ${pmos} ${mir}
${prefix}15 n12 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}18 vb4 n12 vin1 vin1 ${pmos} ${mir}
${prefix}19 vout1 n25 vin1 vin1 ${pmos} ${mir}
${prefix}20 n25 n24 vin1 vin1 ${pmos} ${mir}
${prefix}21 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}22 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}23 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}25 n13 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}26 n25 n13 vss vss ${nmos} ${width}
${prefix}27 n24 n27 vss vss ${nmos} ${width}
${prefix}28 n20 vb6 vss vss ${nmos} ${width}
${prefix}29 n17 vb7 n20 vss ${nmos} ${width}
${prefix}30 n21 n16 n20 vss ${nmos} ${width}
${prefix}31 n16 n27 vss vss ${nmos} ${width}
${prefix}32 n13 n13 vss vss ${nmos} ${width}
${prefix}33 n13 n27 vss vss ${nmos} ${width}
C34 vout1 n26 1p
C35 vout1 n27 1p
C36 n27 n16 1p
R37 n26 vss 10k
R38 vout1 n26 10k
.ends sky_at_2496
