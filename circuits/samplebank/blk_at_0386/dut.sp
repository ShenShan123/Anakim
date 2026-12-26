* Adapted from Analog Circuits SKY130. analogtobi_0386, core. See docs/blocks.md.
.subckt blk_at_0386 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vclk1 vin1 vss ${nmos} ${width}
${prefix}2 vin1 vclk2 vout1 vdd ${pmos} ${mir}
C3 vout1 vss 1p
.ends blk_at_0386
