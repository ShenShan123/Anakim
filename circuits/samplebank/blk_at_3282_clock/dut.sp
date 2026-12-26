* Adapted from Analog Circuits SKY130. analogtobi_3282, clock. See docs/blocks.md.
.subckt blk_at_3282_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n18 n14 vss ${nmos} ${width}
${prefix}17 n15 n19 n16 vss ${nmos} ${width}
${prefix}18 n15 n18 vss vss ${nmos} ${width}
${prefix}19 n14 n19 vss vss ${nmos} ${width}
C20 n16 vout1 1p
C21 n15 n14 1p
${prefix}22 vss n7 n18 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}26 vss n8 n19 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3282_clock
