* Adapted from Analog Circuits SKY130. analogtobi_2684, core. See docs/blocks.md.
.subckt blk_at_2684 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n10 n11 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb1 vss vss ${nmos} ${width}
${prefix}13 n7 vb1 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n9 vdd vdd ${pmos} ${mir}
R16 vb1 n7 10k
${prefix}17 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}18 n10 vclk2 n11 vss ${nmos} ${width}
C19 n11 vout1 1p
C20 n10 vss 1p
.ends blk_at_2684
