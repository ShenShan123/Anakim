* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2459 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n15 vb1 n27 vin1 ${pmos} ${mir}
${prefix}2 n19 vb1 n26 vin1 ${pmos} ${mir}
${prefix}3 n11 vb1 n25 vin1 ${pmos} ${mir}
${prefix}4 n29 vb1 n24 vin1 ${pmos} ${mir}
${prefix}5 n27 n15 vin1 vin1 ${pmos} ${mir}
${prefix}6 n26 n19 vin1 vin1 ${pmos} ${mir}
${prefix}7 n25 n15 vin1 vin1 ${pmos} ${mir}
${prefix}8 n24 n19 vin1 vin1 ${pmos} ${mir}
${prefix}9 n11 n12 n23 vss ${nmos} ${width}
${prefix}10 n29 n12 n22 vss ${nmos} ${width}
${prefix}11 n19 n28 n17 vss ${nmos} ${width}
${prefix}12 n15 vref1 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n23 n11 vss vss ${nmos} ${width}
${prefix}15 n22 n11 vss vss ${nmos} ${width}
${prefix}16 n30 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n30 vss ${nmos} ${width}
${prefix}18 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}19 n13 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n16 vss vss ${nmos} ${width}
${prefix}22 n16 n16 vss vss ${nmos} ${width}
${prefix}23 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}24 vb4 n13 vin1 vin1 ${pmos} ${mir}
${prefix}25 n16 n13 vin1 vin1 ${pmos} ${mir}
${prefix}26 vout1 n26 vin1 vin1 ${pmos} ${mir}
${prefix}27 n26 n24 vin1 vin1 ${pmos} ${mir}
${prefix}28 n24 n24 vin1 vin1 ${pmos} ${mir}
${prefix}29 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}30 n18 n18 vin1 vin1 ${pmos} ${mir}
${prefix}31 n17 n18 vin1 vin1 ${pmos} ${mir}
${prefix}32 n14 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}33 n26 n14 vss vss ${nmos} ${width}
${prefix}34 n24 n29 vss vss ${nmos} ${width}
${prefix}35 n20 vb6 vss vss ${nmos} ${width}
${prefix}36 n18 vb7 n20 vss ${nmos} ${width}
${prefix}37 n21 n17 n20 vss ${nmos} ${width}
${prefix}38 n17 n29 vss vss ${nmos} ${width}
${prefix}39 n14 n14 vss vss ${nmos} ${width}
${prefix}40 n14 n29 vss vss ${nmos} ${width}
C41 vout1 n28 1p
C42 vout1 n29 1p
C43 n29 n17 1p
R44 n28 vss 10k
R45 vout1 n28 10k
.ends sky_at_2459
