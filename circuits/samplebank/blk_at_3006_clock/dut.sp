* Adapted from Analog Circuits SKY130. analogtobi_3006, clock. See docs/blocks.md.
.subckt blk_at_3006_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n13 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vss n14 n17 ${pmos} ${mir}
C8 vout1 n16 1p
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n9 n11 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb1 vdd vdd ${pmos} ${mir}
R15 n11 n9 10k
${prefix}16 vin1 n18 n12 vss ${nmos} ${width}
${prefix}17 n12 n19 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
${prefix}20 vss n7 n18 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}24 vss n8 n19 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3006_clock
