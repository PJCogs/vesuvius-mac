---
title: "Tutorial: Ink Detection"
sidebar_label: "Ink Detection"
---

import BeforeAfter from '@site/src/components/BeforeAfter';

<head>
  <html data-theme="dark" />

  <meta
    name="description"
    content="Vesuvius Challenge ink detection tutorial: train a machine learning model to find carbon ink in Herculaneum scroll segments, from dataset to training to inference."
  />

  <meta property="og:type" content="website" />
  <meta property="og:url" content="https://scrollprize.org" />
  <meta property="og:title" content="Vesuvius Challenge" />
  <meta
    property="og:description"
    content="Vesuvius Challenge ink detection tutorial: train a machine learning model to find carbon ink in Herculaneum scroll segments, from dataset to training to inference."
  />
  <meta
    property="og:image"
    content="https://scrollprize.org/img/social/opengraph.jpg"
  />

  <meta property="twitter:card" content="summary_large_image" />
  <meta property="twitter:url" content="https://scrollprize.org" />
  <meta property="twitter:title" content="Vesuvius Challenge" />
  <meta
    property="twitter:description"
    content="Vesuvius Challenge ink detection tutorial: train a machine learning model to find carbon ink in Herculaneum scroll segments, from dataset to training to inference."
  />
  <meta
    property="twitter:image"
    content="https://scrollprize.org/img/social/opengraph.jpg"
  />
</head>

import ChatCallout from '@site/src/components/ChatWidget/ChatCallout';


*Last updated: September 6, 2026*

<ChatCallout prefill="Walk me through the ink detection tutorial" />

Ink detection is the final step in the pipeline. Starting with the flattened surface of a papyrus sheet ([segmented](/tutorial_VC3D) from the 3D X-ray scan), we locate the ink so that the writing can be read.

The difficulty with the Herculaneum Papyri is that carbon ink and carbonized papyrus have almost the same density. In an X-ray scan, it is therefore very difficult to distinguish one from the other by eye. A *detached* fragment makes this particularly clear because we can photograph the exposed writing directly. The letters are faint in a color photograph and quite clear at 1000&nbsp;nm in the infrared, yet barely distinguishable in the X-ray CT scan.

<figure>
  <div className="flex flex-wrap justify-center">
    <div className="w-[31%] mr-[2%]">
      <img src="/img/tutorials/ink-modality-color.webp" />
      <div className="text-center text-sm text-dim">(a) Color photograph</div>
    </div>
    <div className="w-[31%] mr-[2%]">
      <img src="/img/tutorials/ink-modality-infrared.webp" />
      <div className="text-center text-sm text-dim">(b) 1000&nbsp;nm infrared</div>
    </div>
    <div className="w-[31%]">
      <img src="/img/tutorials/ink-modality-xray.webp" />
      <div className="text-center text-sm text-dim">(c) X-ray CT</div>
    </div>
  </div>
  <figcaption className="mt-0">Three images of the same detached fragment (P.Herc. Paris 2 fr. 47). The writing is faint in visible light, sharp in infrared, and nearly gone in the X-ray. Source: Stephen Parsons, <a href="https://uknowledge.uky.edu/cs_etds/138/"><em>Hard-Hearted Scrolls</em></a>.</figcaption>
</figure>

Why use X-rays, then? Visible and infrared light cannot penetrate the papyrus of a *rolled* scroll. X-ray CT lets us examine the interior of an intact scroll at high resolution, even though the ink contrast is poor. Our task is to recover enough of that contrast computationally to make the writing readable.

There are still signs of ink in the scan. In PHerc. Paris. 4, for example, ink can form a thin layer on the papyrus surface. In a flattened surface volume, this sometimes appears as **crackle**, resembling dried, cracked mud slightly raised above the papyrus. Crackle is one of several clues in the surface morphology. Other scrolls have less consistent signals, which may show up as fine texture, local roughness, deposits, or deformation.

<figure>
  <a href="/img/tutorials/ink-signal-volumetric.webp" target="_blank"><img src="/img/tutorials/ink-signal-volumetric.webp" /></a>
  <figcaption className="mt-0">The ink signal in the data: (a) a slice through the CT volume, (b) the same region with the ink segmented in red, and (c) a flattened surface volume where the crackle texture and the letter π are visible directly. Source: <a href="https://arxiv.org/abs/2606.29085">the PHerc. 1667 paper</a>.</figcaption>
</figure>

Researchers first found [letters inside an intact scroll](/firstletters) by spotting this crackle in raw surface volumes. Most scrolls, however, do not show such obvious letters. A model trained on known ink can detect patterns that are difficult to distinguish by eye. Several scrolls have yet to yield their first letters, and each carries a \$50,000 award under the open [First Letters Prizes](/prizes#first-letters-prizes). This tutorial will show you how to use a model alongside your own visual inspection. You might find writing that nobody has seen in 2,000 years.

### How ink detection works

The model recovers an ink signal; it does not read the text. It examines a small patch of the surface volume (the stack of slices sampled around the papyrus surface) and estimates the probability of ink at each pixel. We combine those predictions into an image that a person can examine for writing.

During training, we select a pixel in a binary label image, sample a subvolume at the corresponding coordinates, and use the known label to update the model weights through backpropagation:

<figure>
  <video autoPlay playsInline loop muted className="w-[100%] " poster="/img/tutorials/ink-training-anim3-dark.webp">
    <source src="/img/tutorials/ink-training-anim3-dark.webm" type="video/webm"/>
  </video>
</figure>

Once trained, the model can estimate the label image for data it has not seen before:

<figure>
  <video autoPlay playsInline loop muted className="w-[100%]" poster="/img/tutorials/ink-detection-anim3-dark.webp">
    <source src="/img/tutorials/ink-detection-anim3-dark.webm" type="video/webm"/>
  </video>
</figure>

The earliest ink labels came from detached fragments. Their exposed writing can be photographed in infrared and aligned with the surface volume. For intact scrolls, we build labels **iteratively**: run an existing model on a segment, inspect the predictions, label the clearly visible letter strokes, and retrain with the additional labels. Repeating this process has allowed ink detection to progress from individual letters to entire scrolls.

This approach recently led to the complete virtual unwrapping and reading of PHerc. 1667, the first Herculaneum scroll to be digitally unrolled and read in full without physically opening it. [The paper](https://arxiv.org/abs/2606.29085) describes the methods, including the labeling and validation procedures used in this tutorial.

Using predictions to create labels introduces a risk of reinforcing mistakes. We take several precautions:

* The model sees only small local patches, smaller than a complete letter, so it cannot learn to "draw" plausible letterforms.
* We label only strokes that are clearly visible and can be found consistently.
* **Validation regions** are excluded from training to help assess how well the model generalizes.
* Papyrologists review the final readings. The predictions do not replace their judgment.

The remainder of the tutorial walks through setting up the training pipeline, downloading labeled data, training a model, and running inference on a scroll segment. The instructions are written for Linux (WSL2 is recommended for Windows users) and assume an NVIDIA GPU with CUDA already working.

### The dataset

We will use the [`ink-labels` dataset](/data_datasets#ink-labels-2026-07), organized by scroll in the [`scrollprize/datasets` storage bucket](https://huggingface.co/buckets/scrollprize/datasets/tree/ink) on Hugging Face. The full dataset is hundreds of GB. To keep the tutorial manageable, we will work through the entire process using **one segment** from PHerc. Paris. 4 (Scroll 1), which requires about 25 GB:

```bash
uvx --from huggingface_hub hf buckets sync \
  hf://buckets/scrollprize/datasets/ink/phercparis4/w00_20231016151002 \
  ./ink-dataset/phercparis4/w00_20231016151002
```

Like `rsync`, `hf buckets sync` can resume an interrupted download and transfers only files that have changed. If you encounter rate limits, create a free account and generate a read token under **Settings → Access Tokens**. Then run `uvx --from huggingface_hub hf auth login` once or set `HF_TOKEN=hf_...` in your environment.

Each segment has its own folder containing the surface geometry (`.tifxyz`), surface volume, and labels, arranged as the training pipeline expects:

```
ink-dataset/phercparis4/
└── w00_20231016151002/
    ├── x.tif                                    # surface geometry: 3D coordinates
    ├── y.tif                                    #   of every surface pixel
    ├── z.tif
    ├── meta.json
    ├── w00_20231016151002.zarr                  # surface volume (image data)
    ├── w00_20231016151002_inklabels.zarr        # binary ink labels
    ├── w00_20231016151002_inklabels.tif         #   (and the editable TIFF original)
    ├── w00_20231016151002_supervision_mask.zarr # where the labels are trustworthy
    └── w00_20231016151002_supervision_mask.tif
```

There are three types of label files to be aware of:

* **Ink labels** — a binary image aligned with the segment. White represents ink and black represents areas without ink.
* **Supervision mask** — identifies the areas where we trust the labels. Only pixels inside this mask contribute to the training loss. White pixels in the ink label image are positive examples (ink), and black pixels are negative examples (no ink). Pixels outside the mask are ignored, including unlabeled or uncertain areas.
* **Validation mask** — some segments include a `<segment>_validation_mask.zarr` file. It identifies a labeled region reserved for measuring accuracy rather than training. Segments without this file, including our tutorial segment, can still be used for training but will not produce validation metrics of their own.

The following crop from the tutorial segment shows how the labels work. A human labeler marked the strokes that were clearly and consistently visible on the surface volume:

<figure>
  <a href="/img/tutorials/ink-labels-overlay-w00.webp" target="_blank"><img src="/img/tutorials/ink-labels-overlay-w00.webp" /></a>
  <figcaption className="mt-0">A crop of the tutorial segment's surface volume with its ink labels overlaid in red</figcaption>
</figure>

The supervision mask includes the strokes *and* the surrounding clean papyrus. The background provides negative training examples, which are just as important as the ink itself:

<figure>
  <a href="/img/tutorials/ink-supervision-overlay-w00.webp" target="_blank"><img src="/img/tutorials/ink-supervision-overlay-w00.webp" /></a>
  <figcaption className="mt-0">The supervision mask (green) marks where labels are trustworthy: both the ink strokes (red) and the unlabeled background inside the green region are used for training</figcaption>
</figure>

:::info
The filename prefixes must match the segment folder name exactly. For example, `w00_20231016151002` must contain `w00_20231016151002_inklabels.zarr`, `w00_20231016151002_supervision_mask.zarr`, etc. The pipeline relies on this naming convention to find segments and their labels.
:::

### Setting up the pipeline

You can find the ink detection pipeline in the [villa repository](https://github.com/ScrollPrize/villa), under the `ink_detection` subpackage of `vesuvius`. The Python environment is managed with [uv](https://docs.astral.sh/uv/getting-started/installation/).

```bash
git clone https://github.com/ScrollPrize/villa.git
cd villa/vesuvius
uv sync --extra models
```

The command `uv sync --extra models` creates a virtual environment and installs the locked dependencies, including PyTorch and zarr. The `models` extra includes the machine-learning dependencies, so we will use it throughout the tutorial. Check that PyTorch recognizes your GPU:

```bash
uv run --extra models python -c "import torch; print(torch.__version__, '| cuda:', torch.cuda.is_available())"
```

:::note macOS (Apple Silicon)
Apple Silicon Macs can also run the setup above and the flat inference commands later in this tutorial. PyTorch uses the Apple GPU through its MPS backend. There are three differences to account for:

* `uv sync --extra models` builds two C++ packages from this repository (`vc_reader` and `volume-cartographer`). Before running it, install the native dependencies listed under `required_formulae` in [`volume-cartographer/scripts/build_macos.sh`](https://github.com/ScrollPrize/villa/blob/main/volume-cartographer/scripts/build_macos.sh).
* Use Homebrew’s LLVM compiler and archive tools in place of the Apple versions. Run the sync as follows:

  ```bash
  BREW="$(brew --prefix)"; LLVM="$BREW/opt/llvm/bin"
  export PATH="$LLVM:$PATH" CC="$LLVM/clang" CXX="$LLVM/clang++" SDKROOT="$(xcrun --show-sdk-path)"
  export CMAKE_PREFIX_PATH="$BREW/opt/sqlite:$BREW/opt/openssl@3"
  export PKG_CONFIG_PATH="$BREW/opt/sqlite/lib/pkgconfig:$BREW/opt/openssl@3/lib/pkgconfig"
  export CMAKE_ARGS="-DCMAKE_AR=$LLVM/llvm-ar -DCMAKE_RANLIB=$LLVM/llvm-ranlib -DCMAKE_C_COMPILER_AR=$LLVM/llvm-ar -DCMAKE_C_COMPILER_RANLIB=$LLVM/llvm-ranlib -DCMAKE_CXX_COMPILER_AR=$LLVM/llvm-ar -DCMAKE_CXX_COMPILER_RANLIB=$LLVM/llvm-ranlib -DCMAKE_NM=$LLVM/llvm-nm"
  uv sync --extra models
  ```

* CUDA is not available on Apple Silicon. Check whether PyTorch can access the Apple GPU instead:

  ```bash
  uv run --extra models python -c "import torch; print(torch.__version__, '| mps:', torch.backends.mps.is_available())"
  ```

Inference picks the Apple GPU by default (`--device auto`). As a reference point, the pretrained 9 µm model (see the section on cross-scroll models below) on the published w035 surface volume (5820×5240, 28 slices) takes about 1.5 minutes on an M5 MacBook Pro, against about 7 minutes with `--device cpu`. Tested on macOS 27: this setup, flat inference with the pretrained 9 µm models, and a short training run of the 9 µm recipe with `"mixed_precision": "no"`. Not tested: the training config in this tutorial at full length, and the native 3D modes.
:::

### Training

Training settings are kept in a JSON file. Create the `configs` folder and save the following as `configs/ink_tutorial.json`. Set `segments_path` to the folder where you downloaded your segments:

```json
{
  "out_dir": "runs/ink_tutorial",
  "seed": 42,

  "mode": "flat",
  "model_type": "vesuvius_unet",
  "in_channels": 1,
  "model_config": { "autoconfigure": true, "z_projection_mode": "max" },
  "targets": { "ink": { "out_channels": 1, "activation": "none", "z_projection_mode": "max" } },

  "patch_size": [64, 256, 256],
  "patch_overlap": 0.5,
  "patch_min_labeled_coverage": 0.05,

  "batch_size": 2,
  "num_iterations": 20000,
  "learning_rate": 0.01,
  "mixed_precision": "fp16",
  "dataloader_workers": 4,

  "val_every": 500,
  "save_every": 1000,

  "verify_finite_gradients_steps": 200,
  "max_amp_overflow_events": 4,

  "datasets": [
    {
      "segments_path": "/path/to/ink-dataset/phercparis4",
      "segments": ["w00_20231016151002"],
      "volume_scale": "0"
    }
  ]
}
```

A few settings are worth explaining:

* `mode: "flat"` trains directly on the pre-rendered surface volume zarrs. This is the standard **2.5D** setup: the model takes a 3D patch of the surface volume as input and predicts a 2D ink image as output. Nothing is rendered on the fly. (The pipeline also has native 3D modes — `full_3d`, `full_3d_single_wrap` — which instead sample patches on the fly from the original scroll volume using the `.tifxyz` coordinates; they get [their own section](#native-3d-training-and-inference) below.)
* `z_projection_mode: "max"` is what makes it 2.5D — the network processes the patch in 3D, then the ink head collapses the depth axis with a max-projection to produce the 2D prediction. (`mean`, `logsumexp`, and `learned_mlp` are alternative projections to experiment with.)
* `patch_size` is the `[z, y, x]` size of the patches sampled around the surface: 64 slices deep, 256×256 pixels across. Each dimension must be divisible by the network's pooling factors — the trainer prints the required factors and adjusts or complains if they don't match.
* `patch_overlap: 0.5` means training patches are sampled with a half-patch stride across each segment.
* `patch_min_labeled_coverage: 0.05` skips training patches whose ink labels cover less than 5% of the patch, so training focuses on labeled regions.
* `val_every` controls how often validation metrics are computed on the validation-mask regions, and `save_every` how often checkpoints are written.
* `verify_finite_gradients_steps` and `max_amp_overflow_events` audit the start of mixed-precision training: for the first 200 steps the gradients are checked to be finite, tolerating up to four gradient-scaler overflow events (an overflow on the very first fp16 step is common and harmless).
* `segments_path` points at the *folder of segments*, not a single segment — the trainer picks up every valid segment it finds there, so the same config keeps working as you add more. One segment is enough for a real first model. The explicit `segments` list narrows discovery to the named segments, which keeps the run deterministic if the folder also contains helper directories that aren't complete labeled segments; drop it to train on everything in the folder.

Start the training run:

```bash
uv run --extra models python -m vesuvius.ink_detection.training.train configs/ink_tutorial.json
```

The trainer discovers your segments, finds all training patches inside the supervision masks (excluding the validation regions), and starts training. Patch discovery can take a while on large datasets; the result is cached as a JSON file in `out_dir`, keyed by patch size, overlap, and label version, so re-runs with the same settings skip it. With this config, the full 20,000-iteration run takes about an hour and a half on a single H100. While it runs you will see the loss printed to the console, and in `runs/ink_tutorial/` you will find:

* `ckpt_001000.pth`, `ckpt_002000.pth`, ... — checkpoints, saved every `save_every` iterations.
* `train_previews/` (and `val_previews/`, when there is a validation set) — periodic image previews of the model's predictions next to the labels. Watching the previews go from noise to letter strokes is the most satisfying part of the process.

If your dataset includes segments with validation masks, the model is also evaluated on those held-out regions at each validation step, reporting balanced accuracy — how well it detects ink in areas it was never trained on. If training loss keeps dropping while validation accuracy stalls, the model is starting to overfit your labels. (The tutorial segment has no validation mask, so this first run reports training loss only.) You can stop training at any time with `ctrl+c` and use the most recently saved checkpoint.

:::tip
If you run out of GPU memory, reduce `batch_size` to 1, or reduce the `patch_size` to `[64, 128, 128]`. For multi-GPU training, launch through Accelerate instead: `uv run --extra models accelerate launch --num_processes 2 --module vesuvius.ink_detection.training.train configs/ink_tutorial.json`.
:::

:::tip
To log metrics and previews to Weights & Biases, add `"wandb_project": "ink-detection"` and `"wandb_entity": "your-username"` to the config and run `uv run wandb login` once.
:::

### Inference

Run the trained model on the same segment to generate an ink prediction image:

```bash
uv run --extra models python -m vesuvius.ink_detection.inference.infer \
  /path/to/ink-dataset/phercparis4/w00_20231016151002/w00_20231016151002.zarr \
  runs/ink_tutorial/ckpt_020000.pth \
  predictions/w00_20231016151002.tif \
  --overlap 0.5 --blend-mode hann \
  --batch-size 4
```

The three positional arguments are the segment's surface volume, the checkpoint (here the last one written by the 20,000-iteration run above), and the output path. (`--overlap 0.5 --blend-mode hann` spell out the defaults, 50% overlap with Hann blending, so the command stays reproducible.) The model slides across the whole segment in overlapping windows, blends the overlapping predictions, and writes a grayscale TIFF where each pixel's brightness (0–255) is the predicted probability of ink. Expect this to take on the order of an hour on a single GPU for a full segment. Open the result in any image viewer, and if all went well, you'll see letters, including outside the regions you had labels for.

:::tip
For a faster first look, pass `--mask-path region.tif` — a grayscale TIFF the size of the segment where nonzero pixels mark the region to predict — to limit inference to an area of interest.
:::

Other inference options:

* `--gpus 0,1` — run on multiple GPUs.
* `--tta-mirror` — average predictions over mirrored versions of each patch (slower, slightly better).
* `--layer-start` / `--layer-end` — restrict which depth layers of the surface volume are used.
* `--direction both` — also write a depth-reversed prediction (as `<output>_reverse.tif`), useful when you aren't sure which side of the surface volume faces the ink.

Below is the prediction for the tutorial segment. White shows the model output, and red shows the ink labels used during training:

<figure>
  <a href="/img/tutorials/ink-prediction-w00.webp" target="_blank"><img src="/img/tutorials/ink-prediction-w00.webp" /></a>
  <figcaption className="mt-0">The trained model's ink prediction for the tutorial segment. Red: the handful of letters it was trained on. Everything else it found on its own.</figcaption>
</figure>

### Native 3D: training and inference

So far we have used the 2.5D approach, taking a pre-rendered surface volume zarr and producing a 2D ink image. The pipeline can also operate **natively in 3D** without a rendered surface volume. For each training patch, it locates the segment in the original scroll volume using the `.tifxyz` coordinates, samples a 3D crop on demand, and projects the 2D labels into the crop near the surface. Predictions are made directly in scroll space.

There are two native 3D modes. `full_3d` uses the raw volume crops. `full_3d_single_wrap` adds a second input channel identifying voxels that belong to the segment’s own papyrus wrap. This helps distinguish the target surface from neighboring wraps in the same crop, so we recommend the latter mode.

#### Native 3D training

Create `configs/ink_full3d.json`. It is the same shape as the 2.5D config with a few changes: the mode, no z-projection (the prediction stays 3D), a `full_3d` block controlling the label projection, an on-disk cache for the streamed volume chunks, and a dataset entry that gains a `volume_path` pointing at the original scroll volume and trains at pyramid level 2 instead of full resolution:

```json
{
  "out_dir": "runs/ink_full3d",
  "seed": 42,

  "mode": "full_3d_single_wrap",
  "model_type": "vesuvius_unet",
  "model_config": { "autoconfigure": true },
  "targets": { "ink": { "out_channels": 1, "activation": "none" } },

  "patch_size": [80, 128, 128],
  "patch_overlap": 0.5,
  "patch_min_labeled_coverage": 0.05,

  "full_3d": {
    "label_projection_half_thickness": 8,
    "background_projection_half_thickness": 8
  },

  "batch_size": 8,
  "num_iterations": 20000,
  "learning_rate": 0.01,
  "warmup_steps": 1000,
  "mixed_precision": "fp16",
  "dataloader_workers": 16,
  "prefetch_factor": 2,
  "pin_memory": true,

  "volume_cache_dir": "volume_cache",
  "volume_cache_max_gb": 120,

  "val_every": 1000,
  "save_every": 1000,

  "verify_finite_gradients_steps": 200,
  "max_amp_overflow_events": 4,

  "datasets": [
    {
      "segments_path": "/path/to/ink-dataset/phercparis4",
      "segments": ["w00_20231016151002"],
      "volume_path": "s3://vesuvius-challenge-open-data/PHercParis4/volumes/20260411134726-2.400um-0.2m-78keV-masked.zarr/",
      "volume_scale": "2"
    }
  ]
}
```

* `volume_path` is where the 3D crops come from. The public `vesuvius-challenge-open-data` S3 bucket is read anonymously — no AWS account needed. You can also download the volume locally (or just the chunks your segments touch, with `vesuvius.ink_detection.preprocessing.download_required_zarr_chunks`) and point `volume_path` at the local copy instead.
* `volume_scale: "2"` samples the crops from level 2 of the volume pyramid — 4× downsampled in each axis. That's enough for the tutorial; training at native resolution (`"0"`) can bring further gains, at the cost of a much longer run. Distances in the config are always given in **full-resolution voxels** regardless of `volume_scale` — the pipeline converts them to the trained level internally.
* The `full_3d` block sets how far above and below the surface the 2D ink labels and supervision mask are projected into the crop, in full-resolution voxels (here ±8, so ±2 voxels at level 2).
* `volume_cache_dir` enables an on-disk LRU cache (capped at `volume_cache_max_gb`) for the chunks streamed from `volume_path`: each chunk is downloaded once and re-read from local disk afterwards, which makes both re-runs and inference (which shares the cache) much faster.
* There is no `in_channels` — the native 3D modes set it automatically before model construction. `full_3d_single_wrap` uses two input channels (the volume image and the reconstructed surface mask); plain `full_3d` uses one.

Use the same training entry point with the new configuration:

```bash
uv run --extra models python -m vesuvius.ink_detection.training.train configs/ink_full3d.json
```

On an H100, this configuration takes about ten hours for 20,000 iterations at batch size 8 on the tutorial segment.

:::tip
You can inspect results before the ten-hour run finishes. The trainer saves checkpoints every `save_every` iterations. Run the inference command below with an intermediate checkpoint, such as `ckpt_005000.pth`, and compare the predictions as training progresses.
:::

#### Native 3D inference

For native 3D checkpoints, use `vesuvius.ink_detection.inference.infer_full3d_tifxyz`. It samples patches as during training and produces a sparse 3D OME-Zarr prediction volume rather than a 2D image.

Before running inference, create a `volume_source.txt` file in the segment folder. It should contain a single line with the path or URL of the original scroll volume:

```bash
echo "s3://vesuvius-challenge-open-data/PHercParis4/volumes/20260411134726-2.400um-0.2m-78keV-masked.zarr/" \
  > /path/to/ink-dataset/phercparis4/w00_20231016151002/volume_source.txt
```

With a native 3D checkpoint available, first run the command with `--plan-only`. This checks the volume mapping and reports the number of occupied chunks and patches without writing a prediction:

```bash
uv run --extra models python -m vesuvius.ink_detection.inference.infer_full3d_tifxyz \
  /path/to/ink-dataset/phercparis4/w00_20231016151002 \
  runs/ink_full3d/ckpt_020000.pth \
  predictions/w00_20231016151002_ink.ome.zarr \
  --resolution 2 \
  --overlap 0.5 \
  --batch-size 8 --num-workers 8 \
  --cache-dir volume_cache --cache-max-gb 120 \
  --plan-only
```

Even at level 2 a single segment plans tens of thousands of patches (the tutorial segment plans about 78,000; at full resolution it would be hundreds of thousands). When the printed patch count fits your compute budget, drop `--plan-only` and run the same command for real; the tutorial segment takes about two and a half hours on an H100.

* `--resolution 2` must match the `volume_scale` the checkpoint was trained at.
* `--num-workers 8` prepares patches in parallel worker processes, keeping the GPU supplied.
* `--write-region occupied --chunk-halo 0` restricts the output to just the chunks that actually contain surface points, a useful optimization when you want a smaller, faster run than the default (which also writes a halo of neighboring chunks).
* For `full_3d_single_wrap` checkpoints, the script reconstructs the surface-mask input channel from the `.tifxyz` geometry automatically.

The resulting ink prediction uses the original scroll coordinates, rather than the flattened surface grid:

<figure>
  <video autoPlay playsInline loop muted className="block w-[100%] max-w-[480px] mx-auto" poster="/img/tutorials/ink-3d-prediction-w00.webp">
    <source src="/img/tutorials/ink-3d-prediction-w00.webm" type="video/webm"/>
  </video>
  <figcaption className="mt-0">Slicing through the prediction volume for the tutorial segment. The predicted ink follows the segment's wrap through the scroll.</figcaption>
</figure>

To read it, render it through the segment geometry with VC3D's `vc_render_tifxyz` — the same tool that renders surface volumes from the scroll, just pointed at the prediction volume instead. You'll need a VC3D build on your `PATH`; see the [VC3D tutorial's installation instructions](tutorial_VC3D#installing-vc3d).

```bash
vc_render_tifxyz \
  --volume predictions/w00_20231016151002_ink.ome.zarr \
  --group-idx 0 \
  --scale 1 \
  --scale-segmentation 0.25 \
  --segmentation /path/to/ink-dataset/phercparis4/w00_20231016151002 \
  --num-slices 16 \
  --slice-step 0.5 \
  --cache-gb 16 \
  --tif-output renders/w00_20231016151002_ink
```

This flattens the prediction into a stack of 16 slices spanning the surface, written as one TIFF per slice into the output folder. `--scale-segmentation 0.25` maps the segment's full-resolution `.tifxyz` coordinates into the 4×-downsampled level-2 prediction volume. At that level, `--slice-step 0.5` samples a focused band around the surface without accumulating as much papyrus texture as a wider step; use `--slice-step 1` if you need to search farther along the normal. `--scale 1` preserves the flat grid's output resolution. Finally, take a maximum over the slices to get a single readable image:

```bash
uv run --with numpy --with tifffile --with imagecodecs python -c "
import glob, numpy as np, tifffile
stack = np.stack([tifffile.imread(p) for p in sorted(glob.glob('renders/w00_20231016151002_ink/*.tif'))])
tifffile.imwrite('renders/w00_20231016151002_ink_max.tif', stack.max(axis=0))
"
```

Since we trained on just one segment, it is useful to test the model on a different one. The following image shows the final checkpoint rendered on the central region of `w05_4424`, elsewhere in the same scroll:

<figure>
  <a href="/img/tutorials/ink-3d-w05-20k.webp" target="_blank"><img src="/img/tutorials/ink-3d-w05-20k.webp" /></a>
  <figcaption className="mt-0">The 20,000-iteration checkpoint's prediction on a segment the model never trained on. Letters are starting to show, but this is still far from a good read.</figcaption>
</figure>

Treat this run as a baseline. To improve the results, add training segments and allow more time for training. The next section explains how to obtain the additional data.

### Scaling up: the full dataset

We have worked with a single segment so far. To train on a larger dataset, sync an entire scroll (or several) into the same folder:

```bash
uvx --from huggingface_hub hf buckets sync hf://buckets/scrollprize/datasets/ink/phercparis4 ./ink-dataset/phercparis4
```

The training config doesn't change — `segments_path` already points at the folder, and the trainer picks up every segment in it on the next run. More segments means more diverse training data, which is the single most reliable way to improve the model.

For inference on multiple segments, use folder mode. It applies the checkpoint to each segment in the folder and saves the predictions in a `preds/` directory within each segment:

```bash
uv run --extra models python -m vesuvius.ink_detection.inference.infer \
  --folder /path/to/ink-dataset/phercparis4 \
  --checkpoint-path runs/ink_tutorial/ckpt_020000.pth \
  --batch-size 4
```

### Improving the model: iterative labeling

A model trained on a small dataset will usually find some letters clearly, produce faint predictions for others, and miss some altogether. We improve it by repeating the labeling and training procedure used on the intact scrolls:

1. **Run inference** on the training segments and any new, unlabeled segments.
2. **Inspect the predictions.** Find areas where you can clearly distinguish letter strokes.
3. **Extend the labels.** Paint the visible strokes white in the ink label image. Extend the supervision mask to include the strokes *and* the surrounding clean papyrus, which supplies the negative training examples.
4. **Retrain** using the expanded set of labels. Either start from scratch or load your previous checkpoint (add `"checkpoint": "runs/ink_tutorial/ckpt_020000.pth"` and `"weights_only": true` to the config).
5. **Repeat.**

You can edit labels in an image editor that supports large images, such as GIMP or Photoshop. After editing or creating TIFF/PNG labels, convert them to the `.zarr` format required by the trainer:

```bash
uv run --extra models python -m vesuvius.ink_detection.preprocessing.create_label_zarrs /path/to/ink-dataset/phercparis4
```

The figure below shows successive labeling passes on PHerc. 1667. The labels (row a) expand from a few strokes to much denser coverage. The predictions (row b) become clearer, as does the reading in a held-out region that was never labeled (row c).

<figure>
  <a href="/img/tutorials/ink-iterative-labeling.webp" target="_blank"><img src="/img/tutorials/ink-iterative-labeling.webp" /></a>
  <figcaption className="mt-0">Pseudo-labeling process. Each column is an iteration. Model 0 is the starting point, not trained on PHerc. 1667. Row a: the training labels created from the previous iteration's inference. Row b: this iteration's prediction, with the labels used overlaid in magenta. Row c: the validation region, never used for creating labels. Source: <a href="https://arxiv.org/abs/2606.29085">the PHerc. 1667 paper</a>.</figcaption>
</figure>

### Ink detection at 9 µm: pretrained cross-scroll models

So far we have trained and tested a model on segments of the same scroll. Finding ink in a previously unread scroll is a different problem: there are no labels available for training, and it is the objective of the open [First Letters Prizes](/prizes#first-letters-prizes). We provide pretrained **cross-scroll models** for this purpose. They were trained on aligned labels from four scrolls (PHerc. 0139, PHerc. 1667, PHerc. Paris. 4, and PHerc. 0814) at a common working resolution of roughly 9&nbsp;µm isotropic.

The models live at [`scrollprize/ink_9um`](https://huggingface.co/scrollprize/ink_9um) on Hugging Face: a small local 3D stem feeding a 2D U-Net, trained twice with only the seed changed (`hybrid_3d2d-seed42/` and `hybrid_3d2d-seed43/`), with seven checkpoints each along the training trajectory (`step-010000.pth` up to `step-075000.pth`).

<figure>
  <a href="/img/tutorials/ink-hybrid-3d2d.svg" target="_blank"><img src="/img/tutorials/ink-hybrid-3d2d.svg" width="900" height="356" style={{height: 'auto'}} alt="Diagram of the hybrid 3D-to-2D ink model: a 17-slice surface volume patch goes through two 3D convolutions, is collapsed along depth by attention pooling and max pooling, concatenated into a 32-channel 2D map, and passed through a six-stage 2D U-Net to produce an ink probability image in which two Greek letters are legible." /></a>
  <figcaption className="mt-0">The hybrid 3D→2D model. A small 3D stem pools the 17-slice patch down to a 2D feature map, and a 2D U-Net predicts ink from that map.</figcaption>
</figure>

Checkpoints can give different results on the same segment, so try more than one. Download an initial checkpoint:

```bash
uvx --from huggingface_hub hf download scrollprize/ink_9um \
  hybrid_3d2d-seed42/step-075000.pth --local-dir checkpoints/ink_9um
```

We will now use one of these models, starting with just the `.tifxyz` surface geometry of a segment. This is also the workflow for finding first letters: render a segment from an unread scroll, apply the shared models, and inspect the predictions.

#### Render your segment at 9 µm

The worked example is **w035**, a PHerc. 0139 segment from the models' own training set, so you know what a good result looks like before trying an unread scroll. Its `.tifxyz` is published on the open-data server (you can find it, along with every other public segment, in the [Data Browser](data_browser/PHerc0139)); for your own segment, use the `.tifxyz` you produced with [VC3D](/tutorial_VC3D) instead:

```bash
aws s3 sync --no-sign-request \
  s3://vesuvius-challenge-open-data/PHerc0139/segments/20260317000000-w035_2026031718/mesh/20260317000000-on-20250728140407-9.362um.tifxyz/ \
  ink-dataset/pherc0139/w035/w035.tifxyz
```

Render the geometry against the scroll's native 9.362&nbsp;µm volume with `vc_render_tifxyz`, the same tool that rendered the prediction volumes above. This time it streams the scroll volume from S3 and writes the surface volume as a Zarr. The 28-slice depth matches how the released segments on the data server are rendered; you can render deeper or shallower if you want to experiment:

```bash
vc_render_tifxyz \
  --volume s3://vesuvius-challenge-open-data/PHerc0139/volumes/20250728140407-9.362um-1.2m-113keV-masked.zarr/ \
  --segmentation ink-dataset/pherc0139/w035/w035.tifxyz \
  --zarr-output ink-dataset/pherc0139/w035/w035_9um.zarr \
  --scale 1 --group-idx 0 --num-slices 28 \
  --cache-gb 16 \
  --voxel-size 9.362 --voxel-unit micrometer \
  --flip-normals
```

* `--volume` takes the S3 volume directly and streams it; fetched chunks persist in VC3D's shared remote cache (`~/.VC3D/remote_cache` by default), so only the parts of the scroll your segment touches ever get downloaded, and a second render of the same area reuses them. `--voxel-size` and `--voxel-unit` record the physical metadata the remote volume can't provide.
* `--flip-normals` reproduces the depth orientation of the published renders and the training labels; for your own segment the orientation is unknown, which is what `--direction both` at inference time is for.

On w035, rendering takes about five minutes and produces a Zarr of approximately 900&nbsp;MB:

<figure>
  <div className="flex flex-wrap justify-center">
    <div className="w-[48%] mr-[2%]">
      <a href="/img/tutorials/ink-9um-w035-render-middle.webp" target="_blank"><img src="/img/tutorials/ink-9um-w035-render-middle.webp" /></a>
      <div className="text-center text-sm text-dim">(a) Middle slice</div>
    </div>
    <div className="w-[48%]">
      <a href="/img/tutorials/ink-9um-w035-render-max.webp" target="_blank"><img src="/img/tutorials/ink-9um-w035-render-max.webp" /></a>
      <div className="text-center text-sm text-dim">(b) Max projection over depth</div>
    </div>
  </div>
  <figcaption className="mt-0">The rendered w035 surface volume: 28 slices of 5820×5240 at 9.362&nbsp;µm. No ink is visible to the eye; that's the model's job.</figcaption>
</figure>

:::tip
If you are working in VC3D, right-click a segment and select **Render**. The dialog exposes the same parameters and runs `vc_render_tifxyz` for you.
:::

(The rendered w035 surface volume is already available in the segment’s `surface-volumes/` folder on the data server if you prefer to skip rendering and go straight to inference.)

#### Run the models

Use the flat inference command from earlier, substituting the newly rendered surface volume and the pretrained checkpoint:

```bash
uv run --extra models python -m vesuvius.ink_detection.inference.infer \
  ink-dataset/pherc0139/w035/w035_9um.zarr \
  checkpoints/ink_9um/hybrid_3d2d-seed42/step-075000.pth \
  predictions/w035_9um.tif \
  --overlap 0.5 --blend-mode hann \
  --batch-size 32
```

The `--batch-size 32` setting requires a large GPU. Reduce it to 4 or 1 if GPU memory is limited.

The training config is stored in each checkpoint, allowing inference to reconstruct the model and its normalization automatically. Keep two points in mind when examining the predictions:

* **The models are sensitive to depth offsets.** If a checkpoint doesn't respond well on your data, the surface may sit at a slightly different depth than the model expects. Try shifting the window with `--layer-start` / `--layer-end`, or average the predictions over a few nearby windows as a simple ensemble. Training jitters the depth window, so the models tolerate small offsets; larger ones can still throw them off.
* **The background doesn't sit at zero.** With label smoothing 0.5, the training targets are 0.25 for background and 0.75 for ink, so predictions tend to occupy a compressed range. If a prediction looks washed out, you may want to rescale it for display (for example `(p − 0.25) / 0.5`, clipped to [0, 1]).

Try both seeds and several checkpoints. If the surface orientation is uncertain, also use `--direction both`. The comparison below shows the two seeds on the w035 render:

<figure>
  <div className="max-w-[480px] mx-auto">
    <BeforeAfter
      beforeImage="/img/tutorials/ink-9um-w035-seed42-20k.webp"
      afterImage="/img/tutorials/ink-9um-w035-seed43-20k.webp"
      beforeLabel="seed 42"
      afterLabel="seed 43"
      heightClass="aspect-[1441/1600]"
    />
  </div>
  <figcaption className="mt-0">The two seeds on the w035 surface volume, both at checkpoint step-020000, rescaled for display. Drag to compare.</figcaption>
</figure>

#### Train the 9 µm recipe yourself

There are several ways to build on these models, including changes to augmentation, longer training runs, different architectures, ensembles, and additional training data. The full training setup is public, and the labels are available in the [`ink_9um` dataset](https://huggingface.co/buckets/scrollprize/datasets/tree/ink_9um):

```bash
uvx --from huggingface_hub hf buckets sync hf://buckets/scrollprize/datasets/ink_9um ./ink_9um
```

It contains labels only: 24 segments annotated on pooled 2.4&nbsp;µm renders (`labels/aligned-scrollprizeorg-21slices/`) and 5 on native 9.362&nbsp;µm renders (`labels/native9-scrollprizeorg-21slices/`), in exactly the segment-folder layout the trainer consumes. The surface volumes come from the open-data server; the dataset README's per-segment tables say which public volume each segment annotates.

The full recipe lives in a single config file. Copy `src/vesuvius/ink_detection/configs/aligned21_hybrid_3d2d.json` from the repo into your `configs/` folder. It defines the hybrid 3D→2D model from the figure above, a jittered 17-of-21 depth window, robust normalization, and batches drawn with fixed per-scroll quotas (29/22/11/2 of 64), and its `datasets` block already lists all 29 training representations: 24 aligned and 5 native, covering 25 physical segments. What it expects from you is each segment's surface volume, at `<segment>/surface-volume.zarr` next to its labels: the native 9.362&nbsp;µm renders are used as they come from the server, and the 2.4&nbsp;µm ones are first pooled to ~9.6&nbsp;µm with `python -m vesuvius.ink_detection.preprocessing.prepare_9um_isotropic_input <in.zarr> <out.zarr>`. Point the `/path/to/ink_9um` placeholder at your synced folder, set `out_dir`, and train:

```bash
uv run --extra models python -m vesuvius.ink_detection.training.train configs/aligned21_hybrid_3d2d.json
```

The full 78,125-iteration run takes about five hours on one H100. To add your own data, label your segments with the same iterative loop from the previous section, place them beside the downloaded ones, and add them to a `datasets` entry. If your scroll mix differs from the released one, adjust (or remove) the `fixed_scroll_prior` quotas: the sampler enforces the per-batch scroll counts and fails fast on a scroll it has no data for.

### What's next

You now have the two main pieces, segmentation and ink detection, needed to turn a 3D X-ray scan of an intact scroll into readable text. Repeated improvements to segments, labels, and models led to the [complete reading of PHerc. 1667](https://arxiv.org/abs/2606.29085). Hundreds of scrolls remain to be read.

Join the [Discord](https://discord.gg/V4fJhvtaQn) to follow the community’s work, browse the open [prizes](/prizes), and contribute to reading the remaining scrolls.
