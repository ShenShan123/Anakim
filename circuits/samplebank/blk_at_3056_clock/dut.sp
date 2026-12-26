* Adapted from Analog Circuits SKY130. analogtobi_3056, clock. See docs/blocks.md.
.subckt blk_at_3056_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vin1 n15 n12 vss ${nmos} ${width}
${prefix}13 n12 n16 n13 vss ${nmos} ${width}
C14 n13 vout1 1p
C15 n12 vss 1p
${prefix}16 vss n7 n15 vss ${nmos} ${width}
${prefix}17 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}18 n7 vclk1 vss vss ${nmos} ${width}
${prefix}19 vdd n7 n15 vdd ${pmos} ${mir}
${prefix}20 vss n8 n16 vss ${nmos} ${width}
${prefix}21 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vclk2 vss vss ${nmos} ${width}
${prefix}23 vdd n8 n16 vdd ${pmos} ${mir}
.ends blk_at_3056_clock
