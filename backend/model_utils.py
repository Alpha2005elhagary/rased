import os
import io
import torch
import torch.nn as nn
from torchvision import transforms, models
from PIL import Image

DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")

# ---- Absolute paths based on this file's location ----
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODELS_DIR = os.path.join(BASE_DIR, "models")


class CNN(nn.Module):
    def __init__(self, num_classes=4):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv2d(3, 32, 3, padding=1), nn.BatchNorm2d(32), nn.ReLU(), nn.MaxPool2d(2),
            nn.Conv2d(32, 64, 3, padding=1), nn.BatchNorm2d(64), nn.ReLU(), nn.MaxPool2d(2),
            nn.Conv2d(64, 128, 3, padding=1), nn.BatchNorm2d(128), nn.ReLU(), nn.MaxPool2d(2),
            nn.Conv2d(128, 256, 3, padding=1), nn.BatchNorm2d(256), nn.ReLU(), nn.MaxPool2d(2),
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(256 * 8 * 8, 512), nn.ReLU(), nn.Dropout(0.5),
            nn.Linear(512, num_classes)
        )

    def forward(self, x):
        return self.classifier(self.features(x))


def _preprocess(img_size):
    return transforms.Compose([
        transforms.Resize((img_size, img_size)),
        transforms.ToTensor(),
        transforms.Normalize(mean=[0.485, 0.456, 0.406],
                             std=[0.229, 0.224, 0.225])
    ])


class ModelRegistry:
    def __init__(self):
        self.models = {}
        self.classes = {}
        self.img_sizes = {}
        self.transforms = {}
        self._load_all()

    def _load_all(self):
        # CNN
        ckpt = torch.load(os.path.join(MODELS_DIR, "cnn_model.pth"), map_location=DEVICE)
        cnn = CNN(len(ckpt["classes"])).to(DEVICE)
        cnn.load_state_dict(ckpt["model_state_dict"])
        cnn.eval()
        self.models["cnn"] = cnn
        self.classes["cnn"] = ckpt["classes"]
        self.img_sizes["cnn"] = ckpt["img_size"]
        self.transforms["cnn"] = _preprocess(ckpt["img_size"])

        # VGG16
        ckpt = torch.load(os.path.join(MODELS_DIR, "vgg16_model.pth"), map_location=DEVICE)
        vgg = models.vgg16(weights=None)
        vgg.classifier = nn.Sequential(
            nn.Linear(512 * 7 * 7, 512), nn.ReLU(), nn.Dropout(0.5),
            nn.Linear(512, 256), nn.ReLU(), nn.Dropout(0.3),
            nn.Linear(256, len(ckpt["classes"]))
        )
        vgg.load_state_dict(ckpt["model_state_dict"])
        vgg = vgg.to(DEVICE)
        vgg.eval()
        self.models["vgg16"] = vgg
        self.classes["vgg16"] = ckpt["classes"]
        self.img_sizes["vgg16"] = ckpt["img_size"]
        self.transforms["vgg16"] = _preprocess(ckpt["img_size"])

    @torch.no_grad()
    def predict(self, model_name, image_bytes):
        if model_name not in self.models:
            raise ValueError(f"Unknown model: {model_name}")
        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        x = self.transforms[model_name](image).unsqueeze(0).to(DEVICE)
        out = self.models[model_name](x)
        probs = torch.softmax(out, dim=1)[0]
        conf, idx = probs.max(0)
        return {
            "predicted_class": self.classes[model_name][idx.item()],
            "confidence": float(conf.item()),
            "all_probabilities": {
                cls: float(p)
                for cls, p in zip(self.classes[model_name], probs.tolist())
            }
        }


registry = ModelRegistry()