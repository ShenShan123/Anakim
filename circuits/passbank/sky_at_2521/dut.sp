* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2521 vb1 vb2 vb3 vb4 vb5 vin1 vout1 vref1 vss
${prefix}1 n25 n25 vss vss ${nmos} ${width}
${prefix}2 n24 n25 vss vss ${nmos} ${width}
${prefix}3 n18 n23 n16 vss ${nmos} ${width}
${prefix}4 n15 vref1 n16 vss ${nmos} ${width}
${prefix}5 n16 n13 vss vss ${nmos} ${width}
${prefix}6 n25 n15 vin1 vin1 ${pmos} ${mir}
${prefix}7 n24 n18 vin1 vin1 ${pmos} ${mir}
${prefix}8 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}9 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 vb1 n14 vss vss ${nmos} ${width}
${prefix}12 n13 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n10 n11 n14 vss ${nmos} ${width}
${prefix}15 n12 n9 n10 vss ${nmos} ${width}
${prefix}16 n11 n11 n10 vss ${nmos} ${width}
${prefix}17 n9 n9 n12 vss ${nmos} ${width}
${prefix}18 n14 n14 vss vss ${nmos} ${width}
${prefix}19 vb2 n12 vss vss ${nmos} ${width}
${prefix}20 n11 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}21 n9 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}22 n14 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}23 vb2 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}24 vout1 n22 vin1 vin1 ${pmos} ${mir}
${prefix}25 n22 n21 vin1 vin1 ${pmos} ${mir}
${prefix}26 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}27 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}28 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}29 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}30 n15 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}31 n22 n15 vss vss ${nmos} ${width}
${prefix}32 n21 n24 vss vss ${nmos} ${width}
${prefix}33 n19 vb5 vss vss ${nmos} ${width}
${prefix}34 n18 vb3 n19 vss ${nmos} ${width}
${prefix}35 n20 n17 n19 vss ${nmos} ${width}
${prefix}36 n17 n24 vss vss ${nmos} ${width}
${prefix}37 n15 n15 vss vss ${nmos} ${width}
${prefix}38 n15 n24 vss vss ${nmos} ${width}
C39 vout1 n23 1p
C40 vout1 n24 1p
C41 n24 n17 1p
R42 n23 vss 10k
R43 vout1 n23 10k
.ends sky_at_2521
