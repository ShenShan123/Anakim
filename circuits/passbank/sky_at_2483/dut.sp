* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2483 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n22 n15 vss vss ${nmos} ${width}
${prefix}2 n19 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n22 vss ${nmos} ${width}
${prefix}4 n27 n12 n19 vss ${nmos} ${width}
${prefix}5 n23 n26 n11 vss ${nmos} ${width}
${prefix}6 n21 vref1 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n21 vin1 ${pmos} ${mir}
${prefix}9 n27 vb3 n23 vin1 ${pmos} ${mir}
${prefix}10 n23 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n21 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n28 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n28 vss ${nmos} ${width}
${prefix}14 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}15 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}16 vb4 n13 vin1 vin1 ${pmos} ${mir}
R17 n16 vss 10k
${prefix}18 vb4 vb4 vss vss ${nmos} ${width}
${prefix}19 n13 vb4 n16 vss ${nmos} ${width}
${prefix}20 vout1 n25 vin1 vin1 ${pmos} ${mir}
${prefix}21 n25 n24 vin1 vin1 ${pmos} ${mir}
${prefix}22 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}23 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}24 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}25 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}26 n14 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}27 n25 n14 vss vss ${nmos} ${width}
${prefix}28 n24 n27 vss vss ${nmos} ${width}
${prefix}29 n20 vb6 vss vss ${nmos} ${width}
${prefix}30 n18 vb7 n20 vss ${nmos} ${width}
${prefix}31 n21 n17 n20 vss ${nmos} ${width}
${prefix}32 n17 n27 vss vss ${nmos} ${width}
${prefix}33 n14 n14 vss vss ${nmos} ${width}
${prefix}34 n14 n27 vss vss ${nmos} ${width}
C35 vout1 n26 1p
C36 vout1 n27 1p
C37 n27 n17 1p
R38 n26 vss 10k
R39 vout1 n26 10k
.ends sky_at_2483
