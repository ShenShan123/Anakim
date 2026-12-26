* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2478 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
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
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 vb4 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}18 vb4 n13 vin1 vin1 ${pmos} ${mir}
${prefix}19 vout1 n24 vin1 vin1 ${pmos} ${mir}
${prefix}20 n24 n23 vin1 vin1 ${pmos} ${mir}
${prefix}21 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}22 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}23 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}25 n14 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}26 n24 n14 vss vss ${nmos} ${width}
${prefix}27 n23 n26 vss vss ${nmos} ${width}
${prefix}28 n19 vb6 vss vss ${nmos} ${width}
${prefix}29 n17 vb7 n19 vss ${nmos} ${width}
${prefix}30 n20 n16 n19 vss ${nmos} ${width}
${prefix}31 n16 n26 vss vss ${nmos} ${width}
${prefix}32 n14 n14 vss vss ${nmos} ${width}
${prefix}33 n14 n26 vss vss ${nmos} ${width}
C34 vout1 n25 1p
C35 vout1 n26 1p
C36 n26 n16 1p
R37 n25 vss 10k
R38 vout1 n25 10k
.ends sky_at_2478
