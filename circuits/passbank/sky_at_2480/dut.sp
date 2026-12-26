* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2480 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n20 n14 vss vss ${nmos} ${width}
${prefix}2 n17 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n20 vss ${nmos} ${width}
${prefix}4 n25 n11 n17 vss ${nmos} ${width}
${prefix}5 n21 n24 n10 vss ${nmos} ${width}
${prefix}6 n19 vref1 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n19 vin1 ${pmos} ${mir}
${prefix}9 n25 vb3 n21 vin1 ${pmos} ${mir}
${prefix}10 n21 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n19 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n26 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n26 vss ${nmos} ${width}
${prefix}14 n11 n12 vin1 vin1 ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}17 vout1 n23 vin1 vin1 ${pmos} ${mir}
${prefix}18 n23 n22 vin1 vin1 ${pmos} ${mir}
${prefix}19 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}20 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}21 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}22 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 n13 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}24 n23 n13 vss vss ${nmos} ${width}
${prefix}25 n22 n25 vss vss ${nmos} ${width}
${prefix}26 n18 vb5 vss vss ${nmos} ${width}
${prefix}27 n16 vb6 n18 vss ${nmos} ${width}
${prefix}28 n19 n15 n18 vss ${nmos} ${width}
${prefix}29 n15 n25 vss vss ${nmos} ${width}
${prefix}30 n13 n13 vss vss ${nmos} ${width}
${prefix}31 n13 n25 vss vss ${nmos} ${width}
C32 vout1 n24 1p
C33 vout1 n25 1p
C34 n25 n15 1p
R35 n24 vss 10k
R36 vout1 n24 10k
.ends sky_at_2480
