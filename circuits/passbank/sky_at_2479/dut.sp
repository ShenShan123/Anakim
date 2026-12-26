* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2479 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n22 n16 vss vss ${nmos} ${width}
${prefix}2 n19 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n13 n22 vss ${nmos} ${width}
${prefix}4 n27 n13 n19 vss ${nmos} ${width}
${prefix}5 n23 n26 n12 vss ${nmos} ${width}
${prefix}6 n21 vref1 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n16 vb3 n21 vin1 ${pmos} ${mir}
${prefix}9 n27 vb3 n23 vin1 ${pmos} ${mir}
${prefix}10 n23 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n21 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n28 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n28 vss ${nmos} ${width}
${prefix}14 n13 n14 vin1 vin1 ${pmos} ${mir}
${prefix}15 n14 vb4 vss vss ${nmos} ${width}
${prefix}16 n11 vb4 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}18 vb4 n14 vin1 vin1 ${pmos} ${mir}
R19 vb4 n11 10k
${prefix}20 vout1 n25 vin1 vin1 ${pmos} ${mir}
${prefix}21 n25 n24 vin1 vin1 ${pmos} ${mir}
${prefix}22 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}23 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}24 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}25 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}26 n15 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}27 n25 n15 vss vss ${nmos} ${width}
${prefix}28 n24 n27 vss vss ${nmos} ${width}
${prefix}29 n20 vb6 vss vss ${nmos} ${width}
${prefix}30 n18 vb7 n20 vss ${nmos} ${width}
${prefix}31 n21 n17 n20 vss ${nmos} ${width}
${prefix}32 n17 n27 vss vss ${nmos} ${width}
${prefix}33 n15 n15 vss vss ${nmos} ${width}
${prefix}34 n15 n27 vss vss ${nmos} ${width}
C35 vout1 n26 1p
C36 vout1 n27 1p
C37 n27 n17 1p
R38 n26 vss 10k
R39 vout1 n26 10k
.ends sky_at_2479
