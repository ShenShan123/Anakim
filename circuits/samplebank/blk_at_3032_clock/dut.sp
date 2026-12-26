* Adapted from Analog Circuits SKY130. analogtobi_3032, clock. See docs/blocks.md.
.subckt blk_at_3032_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
R10 vdd n11 10k
${prefix}11 n15 n11 vss vss ${nmos} ${width}
${prefix}12 n11 n11 vss vss ${nmos} ${width}
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n16 n12 vss ${nmos} ${width}
${prefix}16 n12 n17 n13 vss ${nmos} ${width}
C17 n13 vout1 1p
C18 n12 vss 1p
${prefix}19 vss n7 n16 vss ${nmos} ${width}
${prefix}20 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}23 vss n8 n17 vss ${nmos} ${width}
${prefix}24 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_3032_clock
