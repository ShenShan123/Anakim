* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2482 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n21 n15 vss vss ${nmos} ${width}
${prefix}2 n18 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n21 vss ${nmos} ${width}
${prefix}4 n26 n12 n18 vss ${nmos} ${width}
${prefix}5 n22 n25 n11 vss ${nmos} ${width}
${prefix}6 n20 vref1 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n20 vin1 ${pmos} ${mir}
${prefix}9 n26 vb3 n22 vin1 ${pmos} ${mir}
${prefix}10 n22 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n20 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n27 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n27 vss ${nmos} ${width}
${prefix}14 n12 n13 vin1 vin1 ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n13 n15 vb4 vss ${nmos} ${width}
${prefix}17 n15 vb4 vss vss ${nmos} ${width}
${prefix}18 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}19 n15 n13 vin1 vin1 ${pmos} ${mir}
${prefix}20 vout1 n24 vin1 vin1 ${pmos} ${mir}
${prefix}21 n24 n23 vin1 vin1 ${pmos} ${mir}
${prefix}22 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}23 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}24 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}25 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}26 n14 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}27 n24 n14 vss vss ${nmos} ${width}
${prefix}28 n23 n26 vss vss ${nmos} ${width}
${prefix}29 n19 vb6 vss vss ${nmos} ${width}
${prefix}30 n17 vb7 n19 vss ${nmos} ${width}
${prefix}31 n20 n16 n19 vss ${nmos} ${width}
${prefix}32 n16 n26 vss vss ${nmos} ${width}
${prefix}33 n14 n14 vss vss ${nmos} ${width}
${prefix}34 n14 n26 vss vss ${nmos} ${width}
C35 vout1 n25 1p
C36 vout1 n26 1p
C37 n26 n16 1p
R38 n25 vss 10k
R39 vout1 n25 10k
.ends sky_at_2482
