# dxvk-lumoria

Fork of DXVK specifically to be used with proton-lumoria and FFXI. Enabling functionality like ReShade's Vulkan Layer and other D3D9 features.

## Config options

- `dxvk.useKhronosLoader` (default `False`): load Vulkan through the Khronos loader (`vulkan-1.dll`) before `winevulkan.dll`, so Windows Vulkan layers like ReShade load. Needs a native `vulkan-1.dll` with the `vulkan-1` DLL override set to native.
- `d3d8.allowD3D9Features` (default `True`): D3D8 games can create D3D9-only formats such as INTZ and pixel shaders above 1.4. Format queries still report D3D9-only formats as unavailable.

Set them in `dxvk.conf` or with `DXVK_CONFIG`, for example `DXVK_CONFIG="dxvk.useKhronosLoader = True"`.

## License

DXVK and the patches in `patches/` are under DXVK's zlib license in `LICENSE`.
