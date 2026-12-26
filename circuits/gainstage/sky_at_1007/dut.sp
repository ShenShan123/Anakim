* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1007 vb1 vb10 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vb9 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n19 vb8 n17 vdd ${pmos} ${mir}
${prefix}2 n31 vb8 n16 vdd ${pmos} ${mir}
${prefix}3 n17 vb7 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb7 n37 n37 ${pmos} ${mir}
${prefix}5 n30 vb5 n27 vdd ${pmos} ${mir}
${prefix}6 n34 vb5 n22 vdd ${pmos} ${mir}
${prefix}7 n27 vb4 vdd vdd ${pmos} ${mir}
${prefix}8 n22 vb4 vdd vdd ${pmos} ${mir}
${prefix}9 n35 vb2 n29 vdd ${pmos} ${mir}
${prefix}10 n21 vb2 n23 vdd ${pmos} ${mir}
${prefix}11 n29 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 n35 n33 vdd ${pmos} ${mir}
${prefix}14 vout2 n21 n32 vdd ${pmos} ${mir}
${prefix}15 n33 vb9 vdd vdd ${pmos} ${mir}
${prefix}16 n32 vb9 vdd vdd ${pmos} ${mir}
${prefix}17 n31 vb10 n38 vss ${nmos} ${width}
${prefix}18 n38 n31 vss vss ${nmos} ${width}
${prefix}19 n36 n31 vss vss ${nmos} ${width}
${prefix}20 n19 vb10 n39 vss ${nmos} ${width}
${prefix}21 n39 n19 vss vss ${nmos} ${width}
${prefix}22 n18 vb9 vss vss ${nmos} ${width}
${prefix}23 n33 vin2 n18 vss ${nmos} ${width}
${prefix}24 n17 vin2 n18 vss ${nmos} ${width}
${prefix}25 n32 vin1 n18 vss ${nmos} ${width}
${prefix}26 n16 vin1 n18 vss ${nmos} ${width}
${prefix}27 n30 vb6 vss vss ${nmos} ${width}
${prefix}28 n26 vb6 vss vss ${nmos} ${width}
${prefix}29 n24 vb6 vss vss ${nmos} ${width}
${prefix}30 n34 vb6 vss vss ${nmos} ${width}
${prefix}31 n27 n36 n26 vss ${nmos} ${width}
${prefix}32 n22 vss n26 vss ${nmos} ${width}
${prefix}33 n27 vss n24 vss ${nmos} ${width}
${prefix}34 n22 n20 n24 vss ${nmos} ${width}
${prefix}35 n35 vb3 vss vss ${nmos} ${width}
${prefix}36 n28 vb3 vss vss ${nmos} ${width}
${prefix}37 n25 vb3 vss vss ${nmos} ${width}
${prefix}38 n21 vb3 vss vss ${nmos} ${width}
${prefix}39 n29 n33 n28 vss ${nmos} ${width}
${prefix}40 n23 vss n28 vss ${nmos} ${width}
${prefix}41 n29 vss n25 vss ${nmos} ${width}
${prefix}42 n23 n32 n25 vss ${nmos} ${width}
${prefix}43 n20 n19 vss vss ${nmos} ${width}
${prefix}44 vout1 n30 n36 vss ${nmos} ${width}
${prefix}45 vout2 n34 n20 vss ${nmos} ${width}
C46 vout1 vss 1p
C47 vout2 vss 1p
.ends sky_at_1007
