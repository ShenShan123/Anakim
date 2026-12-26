* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2502 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n26 vref1 n18 n22 ${pmos} ${mir}
${prefix}2 n27 n30 n18 n22 ${pmos} ${mir}
${prefix}3 n18 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n19 vb3 n24 vin1 ${pmos} ${mir}
${prefix}5 n31 vb3 n23 vin1 ${pmos} ${mir}
${prefix}6 n24 n19 vin1 vin1 ${pmos} ${mir}
${prefix}7 n23 n19 vin1 vin1 ${pmos} ${mir}
${prefix}8 n27 vb2 vss vss ${nmos} ${width}
${prefix}9 n26 vb2 vss vss ${nmos} ${width}
${prefix}10 n19 n15 n27 vss ${nmos} ${width}
${prefix}11 n31 n15 n26 vss ${nmos} ${width}
${prefix}12 n32 n15 vss vss ${nmos} ${width}
${prefix}13 n15 n15 n32 vss ${nmos} ${width}
${prefix}14 n15 n16 vin1 vin1 ${pmos} ${mir}
${prefix}15 n12 n13 vb4 vss ${nmos} ${width}
${prefix}16 n14 n11 n12 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n11 n11 n14 vss ${nmos} ${width}
${prefix}19 vb4 vb4 vss vss ${nmos} ${width}
${prefix}20 n16 n14 vss vss ${nmos} ${width}
${prefix}21 n13 n16 vin1 vin1 ${pmos} ${mir}
${prefix}22 n11 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 vb4 n16 vin1 vin1 ${pmos} ${mir}
${prefix}24 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}25 vout1 n29 vin1 vin1 ${pmos} ${mir}
${prefix}26 n29 n28 vin1 vin1 ${pmos} ${mir}
${prefix}27 n28 n28 vin1 vin1 ${pmos} ${mir}
${prefix}28 n25 n25 vin1 vin1 ${pmos} ${mir}
${prefix}29 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}30 n20 n21 vin1 vin1 ${pmos} ${mir}
${prefix}31 n17 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}32 n29 n17 vss vss ${nmos} ${width}
${prefix}33 n28 n31 vss vss ${nmos} ${width}
${prefix}34 n24 vb6 vss vss ${nmos} ${width}
${prefix}35 n21 vb7 n24 vss ${nmos} ${width}
${prefix}36 n25 n20 n24 vss ${nmos} ${width}
${prefix}37 n20 n31 vss vss ${nmos} ${width}
${prefix}38 n17 n17 vss vss ${nmos} ${width}
${prefix}39 n17 n31 vss vss ${nmos} ${width}
C40 vout1 n30 1p
C41 vout1 n31 1p
C42 n31 n20 1p
R43 n30 vss 10k
R44 vout1 n30 10k
.ends sky_at_2502
