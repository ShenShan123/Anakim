* Adapted from Analog Circuits SKY130. analogtobi_0325, core. See docs/blocks.md.
.subckt blk_at_0325 vdd vin1 vout1 vss
${prefix}1 n4 vin1 vss vss ${nmos} ${width}
${prefix}2 vout1 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}4 n4 n4 vdd vdd ${pmos} ${mir}
C5 vout1 vss 1p
.ends blk_at_0325
