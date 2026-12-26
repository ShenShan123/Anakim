* Adapted from Analog Circuits SKY130. analogtobi_2841, core. See docs/blocks.md.
.subckt blk_at_2841 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n9 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 vb1 n8 vss vss ${nmos} ${width}
${prefix}10 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
R12 vdd n8 10k
${prefix}13 n15 n8 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}18 n9 vclk2 n10 vss ${nmos} ${width}
C19 n10 vout1 1p
C20 n9 vss 1p
.ends blk_at_2841
