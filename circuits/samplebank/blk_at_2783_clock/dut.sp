* Adapted from Analog Circuits SKY130. analogtobi_2783, clock. See docs/blocks.md.
.subckt blk_at_2783_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 vb1 n13 n14 vss ${nmos} ${width}
${prefix}3 n14 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 vb2 vss vss ${nmos} ${width}
${prefix}9 vb2 vb2 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vin1 n15 n12 vss ${nmos} ${width}
${prefix}13 n12 n16 n13 vss ${nmos} ${width}
C14 n13 vout1 1p
C15 n12 vss 1p
${prefix}16 vss n8 n15 vss ${nmos} ${width}
${prefix}17 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}18 n8 vclk1 vss vss ${nmos} ${width}
${prefix}19 vdd n8 n15 vdd ${pmos} ${mir}
${prefix}20 vss n9 n16 vss ${nmos} ${width}
${prefix}21 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}22 n9 vclk2 vss vss ${nmos} ${width}
${prefix}23 vdd n9 n16 vdd ${pmos} ${mir}
.ends blk_at_2783_clock
