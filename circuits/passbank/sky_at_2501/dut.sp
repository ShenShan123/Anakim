* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2501 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n23 vref1 n14 n19 ${pmos} ${mir}
${prefix}2 n24 n27 n14 n19 ${pmos} ${mir}
${prefix}3 n14 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n16 vb3 n21 vin1 ${pmos} ${mir}
${prefix}5 n28 vb3 n20 vin1 ${pmos} ${mir}
${prefix}6 n21 n16 vin1 vin1 ${pmos} ${mir}
${prefix}7 n20 n16 vin1 vin1 ${pmos} ${mir}
${prefix}8 n24 vb2 vss vss ${nmos} ${width}
${prefix}9 n23 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n11 n24 vss ${nmos} ${width}
${prefix}11 n28 n11 n23 vss ${nmos} ${width}
${prefix}12 n29 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n29 vss ${nmos} ${width}
${prefix}14 n11 n12 vin1 vin1 ${pmos} ${mir}
${prefix}15 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}16 vb4 n12 vin1 vin1 ${pmos} ${mir}
R17 n15 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n12 vb4 n15 vss ${nmos} ${width}
${prefix}20 vout1 n26 vin1 vin1 ${pmos} ${mir}
${prefix}21 n26 n25 vin1 vin1 ${pmos} ${mir}
${prefix}22 n25 n25 vin1 vin1 ${pmos} ${mir}
${prefix}23 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}24 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}25 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}26 n13 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}27 n26 n13 vss vss ${nmos} ${width}
${prefix}28 n25 n28 vss vss ${nmos} ${width}
${prefix}29 n21 vb6 vss vss ${nmos} ${width}
${prefix}30 n18 vb7 n21 vss ${nmos} ${width}
${prefix}31 n22 n17 n21 vss ${nmos} ${width}
${prefix}32 n17 n28 vss vss ${nmos} ${width}
${prefix}33 n13 n13 vss vss ${nmos} ${width}
${prefix}34 n13 n28 vss vss ${nmos} ${width}
C35 vout1 n27 1p
C36 vout1 n28 1p
C37 n28 n17 1p
R38 n27 vss 10k
R39 vout1 n27 10k
.ends sky_at_2501
